package controller;

import com.google.gson.JsonObject;
import dao.TestDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.EntranceTest;
import model.Question;
import model.QuestionReview;
import model.User;
import org.apache.poi.xwpf.extractor.XWPFWordExtractor;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import utils.AccessControl;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@WebServlet("/test")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
public class TestController extends HttpServlet {

    private static final String ACTION_TASK_STATUS = "taskStatus";
    private static final String ACTION_GENERATE_AI = "generateAI";

    private final TestDAO testDAO = new TestDAO();

    private static final ConcurrentHashMap<String, String> aiTaskStatus = new ConcurrentHashMap<>();
    private static final ConcurrentHashMap<String, Map<String, Object>> aiTaskResult = new ConcurrentHashMap<>();
    private static final ExecutorService aiExecutor = Executors.newFixedThreadPool(2);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        // Polling trạng thái sinh đề AI — PHẢI là GET (client fetch GET)
        if (ACTION_TASK_STATUS.equals(action)) {
            handleTaskStatus(request, response);
            return;
        }

        try {
            if ("take".equals(action)) {
                int testID = Integer.parseInt(request.getParameter("testID"));
                List<EntranceTest> tests = testDAO.getAllTests();
                int testIndex = -1;
                for (int i = 0; i < tests.size(); i++) {
                    if (tests.get(i).getTestID() == testID) {
                        testIndex = i;
                        break;
                    }
                }
                if (!AccessControl.canAccessIndex(user, testIndex, AccessControl.FREE_TEST_LIMIT)) {
                    request.setAttribute("testList", tests);
                    request.setAttribute("hasPaidAccess", false);
                    request.setAttribute("testError", "Bài test này cần đăng ký gói học để mở khóa.");
                    request.getRequestDispatcher("/jsp/test-list.jsp").forward(request, response);
                    return;
                }
                List<Question> questions = testDAO.getQuestionsByTest(testID);
                if (questions == null || questions.isEmpty()) {
                    throw new Exception("Bài kiểm tra không tồn tại hoặc chưa có câu hỏi.");
                }
                request.setAttribute("questions", questions);
                request.setAttribute("testID", testID);
                request.getRequestDispatcher("/jsp/take-test.jsp").forward(request, response);

            } else if ("upload".equals(action)) {
                if (!canManageTests(user)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Quyền truy cập bị từ chối.");
                    return;
                }
                request.getRequestDispatcher("/jsp/upload-test.jsp").forward(request, response);

            } else {
                List<EntranceTest> tests = testDAO.getAllTests();
                request.setAttribute("testList", tests);
                request.setAttribute("hasPaidAccess", AccessControl.hasPaidAccess(user));
                request.getRequestDispatcher("/jsp/test-list.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().print("<h2 style='color:red;'>Lỗi: " + e.getMessage() + "</h2>");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("upload".equals(action)) {
            handleUpload(request, response, user);
        } else if (ACTION_GENERATE_AI.equals(action)) {
            if ("true".equalsIgnoreCase(request.getParameter("async"))) {
                handleGenerateAIAsync(request, response, user);
            } else {
                handleGenerateAI(request, response, user);
            }
        } else if ("submit".equals(action)) {
            handleSubmit(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Action không hợp lệ.");
        }
    }

    private static boolean canManageTests(User user) {
        return user != null
                && ("Admin".equalsIgnoreCase(user.getRole()) || "Mentor".equalsIgnoreCase(user.getRole()));
    }

    private void writeJson(HttpServletResponse response, JsonObject json) throws IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.getWriter().print(json.toString());
    }

    private void handleUpload(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        if (!canManageTests(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Quyền truy cập bị từ chối.");
            return;
        }

        try {
            Part filePart = request.getPart("file");
            if (filePart == null || filePart.getSize() == 0
                    || !filePart.getSubmittedFileName().toLowerCase().endsWith(".docx")) {
                request.setAttribute("error", "Vui lòng chọn file định dạng .docx hợp lệ.");
                request.getRequestDispatcher("/jsp/upload-test.jsp").forward(request, response);
                return;
            }

            List<Question> questions = parseQuestionsFromDocx(filePart.getInputStream());
            if (questions.isEmpty()) {
                request.setAttribute("error", "Định dạng cấu trúc file Word không chính xác.");
                request.getRequestDispatcher("/jsp/upload-test.jsp").forward(request, response);
                return;
            }

            String title = request.getParameter("testTitle");
            if (title == null || title.isBlank()) {
                title = filePart.getSubmittedFileName().replaceFirst("(?i)\\.docx$", "");
            }

            EntranceTest test = new EntranceTest();
            test.setTitle(title.trim());
            test.setCreatedBy(user.getUserId());
            test.setSource("Word");

            testDAO.createTestWithQuestions(test, questions);
            request.getSession().setAttribute("success", "Tải đề thi thành công!");
            response.sendRedirect(request.getContextPath() + "/test");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi Server: " + e.getMessage());
            request.getRequestDispatcher("/jsp/upload-test.jsp").forward(request, response);
        }
    }

    private List<Question> parseQuestionsFromDocx(InputStream is) throws Exception {
        List<Question> questions = new ArrayList<>();
        Question currentQues = null;

        try (XWPFDocument document = new XWPFDocument(is);
             XWPFWordExtractor extractor = new XWPFWordExtractor(document)) {

            String[] lines = extractor.getText().split("\\r?\\n");
            for (String line : lines) {
                String text = line.trim();
                if (text.isEmpty()) continue;

                if (text.matches("^(Q?\\d+|Câu \\d+)\\s*[:\\.].*")) {
                    currentQues = new Question();
                    currentQues.setQuestionText(text.replaceFirst("^(Q?\\d+|Câu \\d+)\\s*[:\\.]\\s*", "").trim());
                } else if (currentQues != null) {
                    if (text.matches("^(Answer|Đáp án)\\s*[:\\.].*")) {
                        currentQues.setCorrectOption(text.replaceAll("^(Answer|Đáp án)\\s*[:\\.]\\s*", "").trim().toUpperCase());
                        questions.add(currentQues);
                        currentQues = null;
                    } else {
                        parseOptionsLine(currentQues, text);
                    }
                }
            }
        }
        return questions;
    }

    private void parseOptionsLine(Question currentQues, String text) {
        int idxA = Math.max(text.indexOf("A."), text.indexOf("A:"));
        int idxB = Math.max(text.indexOf("B."), text.indexOf("B:"));
        int idxC = Math.max(text.indexOf("C."), text.indexOf("C:"));
        int idxD = Math.max(text.indexOf("D."), text.indexOf("D:"));

        if (idxA != -1 && idxB != -1 && idxA < idxB) {
            if (idxC != -1 && idxD != -1 && idxB < idxC && idxC < idxD) {
                currentQues.setOptionA(text.substring(idxA + 2, idxB).trim());
                currentQues.setOptionB(text.substring(idxB + 2, idxC).trim());
                currentQues.setOptionC(text.substring(idxC + 2, idxD).trim());
                currentQues.setOptionD(text.substring(idxD + 2).trim());
            } else {
                currentQues.setOptionA(text.substring(idxA + 2, idxB).trim());
                currentQues.setOptionB(text.substring(idxB + 2).trim());
            }
        } else {
            if (text.startsWith("A.") || text.startsWith("A:")) currentQues.setOptionA(text.substring(2).trim());
            else if (text.startsWith("B.") || text.startsWith("B:")) currentQues.setOptionB(text.substring(2).trim());
            else if (text.startsWith("C.") || text.startsWith("C:")) currentQues.setOptionC(text.substring(2).trim());
            else if (text.startsWith("D.") || text.startsWith("D:")) currentQues.setOptionD(text.substring(2).trim());
        }
    }

    private void handleGenerateAI(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        if (!canManageTests(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Quyền truy cập bị từ chối.");
            return;
        }

        try {
            String language = request.getParameter("language");
            String level = request.getParameter("level");
            String topic = request.getParameter("topic");
            int numQuestions = parseNumQuestions(request.getParameter("numQuestions"));

            List<Question> questions = generateAIQuestionsLLM(language, level, topic, numQuestions);
            int testID = saveGeneratedTest(user, language, level, topic, questions);

            request.getSession().setAttribute("success", "Tạo đề AI thành công! ID: " + testID);
            response.sendRedirect(request.getContextPath() + "/test");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi khi sinh đề: " + e.getMessage());
            request.getRequestDispatcher("/jsp/upload-test.jsp").forward(request, response);
        }
    }

    private void handleGenerateAIAsync(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException {

        if (!canManageTests(user)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            JsonObject err = new JsonObject();
            err.addProperty("error", "Forbidden");
            writeJson(response, err);
            return;
        }

        String language = request.getParameter("language");
        String level = request.getParameter("level");
        String topic = request.getParameter("topic");
        int numQuestions = parseNumQuestions(request.getParameter("numQuestions"));

        String taskId = UUID.randomUUID().toString();
        aiTaskStatus.put(taskId, "running");
        aiTaskResult.remove(taskId);

        final String taskIdFinal = taskId;
        final String langFinal = language;
        final String levelFinal = level;
        final String topicFinal = topic;
        final int numQuestionsFinal = numQuestions;
        final int userId = user.getUserId();

        aiExecutor.submit(() -> {
            try {
                List<Question> questions = generateAIQuestionsLLM(langFinal, levelFinal, topicFinal, numQuestionsFinal);
                int testID = saveGeneratedTest(userId, langFinal, levelFinal, topicFinal, questions);

                Map<String, Object> res = new java.util.HashMap<>();
                res.put("testID", testID);
                res.put("message", "Success");
                aiTaskResult.put(taskIdFinal, res);
                aiTaskStatus.put(taskIdFinal, "done");
            } catch (Exception ex) {
                ex.printStackTrace();
                Map<String, Object> res = new java.util.HashMap<>();
                res.put("message", ex.getMessage() != null ? ex.getMessage() : "Unknown error");
                aiTaskResult.put(taskIdFinal, res);
                aiTaskStatus.put(taskIdFinal, "failed");
            }
        });

        JsonObject ok = new JsonObject();
        ok.addProperty("taskId", taskId);
        ok.addProperty("status", "running");
        writeJson(response, ok);
    }

    private void handleTaskStatus(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String taskId = request.getParameter("taskId");
        JsonObject json = new JsonObject();

        if (taskId == null || taskId.isBlank()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            json.addProperty("status", "error");
            json.addProperty("message", "Task ID required");
            writeJson(response, json);
            return;
        }

        String currentStatus = aiTaskStatus.getOrDefault(taskId, "not_found");
        Map<String, Object> result = aiTaskResult.get(taskId);

        json.addProperty("status", currentStatus);
        if (result != null) {
            if (result.containsKey("testID")) {
                json.addProperty("testID", (Integer) result.get("testID"));
            }
            if (result.containsKey("message")) {
                json.addProperty("message", String.valueOf(result.get("message")));
            }
        }

        writeJson(response, json);

        if ("done".equals(currentStatus) || "failed".equals(currentStatus) || "not_found".equals(currentStatus)) {
            aiTaskStatus.remove(taskId);
            aiTaskResult.remove(taskId);
        }
    }

    private int parseNumQuestions(String param) {
        try {
            int n = Integer.parseInt(param);
            return Math.max(1, Math.min(50, n));
        } catch (Exception e) {
            return 10;
        }
    }

    private int saveGeneratedTest(User user, String language, String level, String topic, List<Question> questions)
            throws Exception {
        return saveGeneratedTest(user.getUserId(), language, level, topic, questions);
    }

    private int saveGeneratedTest(int userId, String language, String level, String topic, List<Question> questions)
            throws Exception {
        EntranceTest test = new EntranceTest();
        String title = topic != null && !topic.isBlank() ? topic.trim() : null;
        if (title == null || title.isBlank()) {
            title = level != null && !level.isBlank() ? level.trim() : "Bài kiểm tra AI";
        }
        test.setTitle(title);
        test.setCreatedBy(userId);
        test.setSource("AI Generate");
        return testDAO.createTestWithQuestions(test, questions);
    }

    private List<Question> generateAIQuestionsLLM(String language, String level, String topic, int num)
            throws Exception {

        String systemPrompt = utils.PromptReader.readPrompt("prompt/Prompt_sinh_de.txt");
        if (systemPrompt == null || systemPrompt.isBlank()) {
            throw new Exception("Khong tim thay file prompt sinh de.");
        }

        boolean isJapanese = language == null || "jp".equalsIgnoreCase(language);
        String langName = isJapanese ? "Tieng Nhat (JLPT)" : "Tieng Trung (HSK)";

        StringBuilder userReq = new StringBuilder();
        userReq.append("Hay sinh dung ").append(num).append(" cau trac nghiem.\n");
        userReq.append("Ngon ngu: ").append(langName).append(".\n");
        if (level != null && !level.isBlank()) {
            userReq.append("Cap do: ").append(level.trim()).append(".\n");
        }
        if (topic != null && !topic.isBlank()) {
            userReq.append("Chu de: ").append(topic.trim()).append(".\n");
        }
        userReq.append("Moi cau hoi va 4 dap an phai bang ").append(isJapanese ? "tieng Nhat" : "tieng Trung")
                .append(", khong dung chu \"Cau hoi mau\", \"Lua chon A/B/C/D\".\n");
        userReq.append("In moi thanh phan tren mot dong rieng, dung format:\n");
        userReq.append("Cau N: ...\nA. ...\nB. ...\nC. ...\nD. ...\nAnswer: X");

        List<model.ChatHistory> hist = new ArrayList<>();
        hist.add(new model.ChatHistory(0, "make_tests", "USER", userReq.toString()));

        String aiText = utils.AIService.getAIResponse(systemPrompt, hist);

        if (utils.AIService.isErrorResponse(aiText)) {
            throw new Exception(aiText != null ? aiText : "AI khong tra ve noi dung.");
        }

        aiText = utils.AIService.cleanModelText(aiText);
        List<Question> out = parseQuestionsFromAIText(aiText);
        normalizeQuestions(out);
        out.removeIf(q -> isPlaceholderQuestion(q) || !hasAllOptions(q));

        if (out.isEmpty()) {
            throw new Exception(
                    "AI da tra loi nhung he thong khong doc duoc dang cau hoi. Thu giam so cau hoac doi chu de.");
        }

        if (out.size() > num) {
            return new ArrayList<>(out.subList(0, num));
        }
        if (out.size() < num) {
            throw new Exception("AI chi tao duoc " + out.size() + "/" + num + " cau hop le. Hay thu lai.");
        }
        return out;
    }

    /** Phát hiện câu fallback / placeholder — không lưu vào DB. */
    private boolean isPlaceholderQuestion(Question q) {
        if (q == null || q.getQuestionText() == null) {
            return true;
        }
        String text = q.getQuestionText().toLowerCase();
        if (text.contains("cau hoi mau") || text.contains("câu hỏi mẫu")
                || text.contains("chon dap an dung (japanese") || text.contains("chon dap an dung (chinese")) {
            return true;
        }
        String[] opts = {q.getOptionA(), q.getOptionB(), q.getOptionC(), q.getOptionD()};
        for (String opt : opts) {
            if (opt == null) continue;
            String o = opt.toLowerCase();
            if (o.contains("lựa chọn") || o.contains("lua chon") || o.matches("(?i)^option\\s*[a-d]$")) {
                return true;
            }
        }
        return false;
    }

    private List<Question> parseQuestionsFromAIText(String aiText) {
        List<Question> out = new ArrayList<>();
        Question cur = null;
        String[] lines = normalizeAIQuestionText(aiText).split("\\r?\\n");

        for (String raw : lines) {
            String line = raw.trim()
                    .replaceFirst("^[-*•]\\s*", "")
                    .replaceFirst("^\\d+\\)\\s*", "")
                    .trim();
            if (line.isEmpty()) continue;

            if (line.matches("^(Câu|Cau|Question|Q)?\\s*\\d+\\s*[:\\.：].*")) {
                if (cur != null && cur.getQuestionText() != null && !cur.getQuestionText().isEmpty()) {
                    out.add(cur);
                }
                cur = new Question();
                cur.setQuestionText(line.replaceFirst("^(Câu|Cau|Question|Q)?\\s*\\d+\\s*[:\\.：]\\s*", "").trim());
                continue;
            }

            if (cur == null) continue;

            if (line.matches("^[Aa]\\s*[:\\.：].*")) {
                cur.setOptionA(line.replaceFirst("^[Aa]\\s*[:\\.：]\\s*", "").trim());
            } else if (line.matches("^[Bb]\\s*[:\\.：].*")) {
                cur.setOptionB(line.replaceFirst("^[Bb]\\s*[:\\.：]\\s*", "").trim());
            } else if (line.matches("^[Cc]\\s*[:\\.：].*")) {
                cur.setOptionC(line.replaceFirst("^[Cc]\\s*[:\\.：]\\s*", "").trim());
            } else if (line.matches("^[Dd]\\s*[:\\.：].*")) {
                cur.setOptionD(line.replaceFirst("^[Dd]\\s*[:\\.：]\\s*", "").trim());
            } else if (line.toLowerCase().startsWith("answer") || line.toLowerCase().startsWith("đáp án")) {
                String s = line.replaceAll("(?i)^(answer|đáp án)\\s*[:\\.：]?\\s*", "").trim();
                if (!s.isEmpty()) {
                    String letter = s.substring(0, 1).toUpperCase();
                    if ("ABCD".contains(letter)) cur.setCorrectOption(letter);
                }
                if (cur.getQuestionText() != null && !cur.getQuestionText().isEmpty()) {
                    out.add(cur);
                }
                cur = null;
            }
        }

        if (cur != null && cur.getQuestionText() != null && !cur.getQuestionText().isEmpty()) {
            out.add(cur);
        }
        return out;
    }

    private String normalizeAIQuestionText(String aiText) {
        if (aiText == null) {
            return "";
        }
        String text = aiText
                .replace('\uFF1A', ':')
                .replace('\u3002', '.')
                .replaceAll("(?i)\\s*/\\s*(A\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s*/\\s*(B\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s*/\\s*(C\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s*/\\s*(D\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s*/\\s*(Answer\\s*[:.]?)", "\n$1")
                .replaceAll("(?i)\\s+(A\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s+(B\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s+(C\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s+(D\\s*[:.])", "\n$1")
                .replaceAll("(?i)\\s+(Answer\\s*[:.]?)", "\n$1");
        return text;
    }

    private void normalizeQuestions(List<Question> out) {
        for (Question q : out) {
            String c = q.getCorrectOption();
            if (c != null && !c.isEmpty() && "ABCD".contains(c.toUpperCase())) {
                q.setCorrectOption(c.substring(0, 1).toUpperCase());
            }
        }
    }

    private boolean hasAllOptions(Question q) {
        return q.getOptionA() != null && !q.getOptionA().isBlank()
                && q.getOptionB() != null && !q.getOptionB().isBlank()
                && q.getOptionC() != null && !q.getOptionC().isBlank()
                && q.getOptionD() != null && !q.getOptionD().isBlank()
                && q.getCorrectOption() != null && "ABCD".contains(q.getCorrectOption());
    }

    private void handleSubmit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int testID = Integer.parseInt(request.getParameter("testID"));
            List<Question> questions = testDAO.getQuestionsByTest(testID);
            List<QuestionReview> reviews = new ArrayList<>();
            int score = 0;
            int num = 1;
            for (Question q : questions) {
                String userAnswer = request.getParameter("q_" + q.getQuestionID());
                QuestionReview review = QuestionReview.from(q, userAnswer, num++);
                reviews.add(review);
                if (review.isCorrect()) {
                    score++;
                }
            }
            request.setAttribute("score", score);
            request.setAttribute("total", questions.size());
            request.setAttribute("reviews", reviews);
            request.setAttribute("testID", testID);
            request.getRequestDispatcher("/jsp/test-result.jsp").forward(request, response);
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }
}
