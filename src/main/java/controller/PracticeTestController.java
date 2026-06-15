package controller;

import dao.TestDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Question;
import model.EntranceTest;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import java.util.ArrayList;
import model.User;

import java.io.IOException;
import java.util.List;

@WebServlet("/practice-test")
public class PracticeTestController extends HttpServlet {

    private final TestDAO testDAO = new TestDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String testIdParam = request.getParameter("testID");

        // TH1: Học viên chọn 1 bài Practice Test cụ thể để làm
        if (testIdParam != null && !testIdParam.trim().isEmpty()) {
            try {
                int testID = Integer.parseInt(testIdParam);
                List<Question> questions = testDAO.getQuestionsByTest(testID);
                EntranceTest test = testDAO.getTestById(testID);
                String testTitle = test != null && test.getTitle() != null && !test.getTitle().isBlank()
                        ? test.getTitle()
                        : "Bài luyện tập";

                request.setAttribute("testTitle", testTitle);
                request.setAttribute("questions", questions);
                request.setAttribute("testID", testID);
                request.setAttribute("submitAction", request.getContextPath() + "/practice-test"); // Action cho Practice

                request.getRequestDispatcher("/jsp/test-taking.jsp").forward(request, response);
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect(request.getContextPath() + "/dashboard?error=load_failed");
            }
        }
        // TH2: Học viên vào mục Practice Test nhưng chưa chọn bài, hiển thị UI để "AI Generate"
        else {
            request.getRequestDispatcher("/jsp/generate-practice.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {
            // HÀNH ĐỘNG 1: Yêu cầu AI tạo bài Practice Test mới
            if ("generate_ai_test".equals(action)) {
                String skill = request.getParameter("skill"); // MultipleChoice hoặc Listening

                // Gọi Gemini qua AIService để sinh câu hỏi (trả về JSON array)
                String systemPrompt = "Sinh 10 câu trắc nghiệm cho kỹ năng: " + skill + ". Trả về một mảng JSON, mỗi phần tử có các trường: questionText, optionA, optionB, optionC, optionD, correctOption (A/B/C/D). Chỉ trả JSON, không thêm chú thích.";
                String aiResp = utils.AIService.getAIResponse(systemPrompt, java.util.Collections.emptyList());
                JsonArray arr = JsonParser.parseString(aiResp).getAsJsonArray();
                List<Question> questions = new ArrayList<>();
                for (JsonElement el : arr) {
                    JsonObject obj = el.getAsJsonObject();
                    Question q = new Question();
                    q.setQuestionText(obj.has("questionText") ? obj.get("questionText").getAsString() : "");
                    q.setOptionA(obj.has("optionA") ? obj.get("optionA").getAsString() : "");
                    q.setOptionB(obj.has("optionB") ? obj.get("optionB").getAsString() : "");
                    q.setOptionC(obj.has("optionC") ? obj.get("optionC").getAsString() : "");
                    q.setOptionD(obj.has("optionD") ? obj.get("optionD").getAsString() : "");
                    q.setCorrectOption(obj.has("correctOption") ? obj.get("correctOption").getAsString() : "A");
                    questions.add(q);
                }

                EntranceTest newTest = new EntranceTest();
                newTest.setTitle(skill != null && !skill.isBlank() ? skill.trim() : "Bài luyện tập AI");
                newTest.setCreatedBy(user.getUserId());
                newTest.setSource("AI Generate");

                int newGeneratedTestID = testDAO.createTestWithQuestions(newTest, questions);

                // Điều hướng sang bài test vừa tạo
                response.sendRedirect(request.getContextPath() + "/practice-test?testID=" + newGeneratedTestID);
            }
            // HÀNH ĐỘNG 2: Học viên nộp bài làm Practice Test
            else {
                String testIdParam = request.getParameter("testID");

                // TODO: LOGIC CHẤM ĐIỂM VÀ LƯU VÀO BẢNG TestResult
                // int score = gradeTest(request, Integer.parseInt(testIdParam));
                // testResultDAO.saveResult(user.getUserId(), Integer.parseInt(testIdParam), score);

                response.sendRedirect(request.getContextPath() + "/dashboard?msg=practice_submitted");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard?error=system");
        }
    }
}
