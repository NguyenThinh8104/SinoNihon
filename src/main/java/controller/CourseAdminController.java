package controller;

import dao.CourseDAO;
import dao.LessonDAO;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Course;
import model.ChatHistory;
import model.User;
import model.Vocabulary;
import utils.AIService;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/course-admin")
public class CourseAdminController extends HttpServlet {

    private final CourseDAO courseDAO = new CourseDAO();
    private final LessonDAO lessonDAO = new LessonDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getStaffUser(request, response);
        if (user == null) {
            return;
        }
        forwardPage(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getStaffUser(request, response);
        if (user == null) {
            return;
        }

        String action = request.getParameter("action");
        try {
            if ("createCourse".equalsIgnoreCase(action)) {
                createCourse(request);
                request.setAttribute("success", "Đã thêm khóa học mới vào My Course.");
            } else if ("addLesson".equalsIgnoreCase(action)) {
                addLesson(request);
                request.setAttribute("success", "Đã thêm bài học và từ vựng vào My Course.");
            } else if ("generateLessonAI".equalsIgnoreCase(action)) {
                generateLessonAI(request, user);
                request.setAttribute("success", "AI đã sinh và thêm bài học mới vào My Course.");
            } else {
                request.setAttribute("error", "Tác vụ không hợp lệ.");
            }
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể lưu nội dung khóa học. Vui lòng thử lại.");
        }

        forwardPage(request, response);
    }

    private void createCourse(HttpServletRequest request) throws Exception {
        String title = required(request, "title", "Vui lòng nhập tên khóa học.");
        String language = required(request, "language", "Vui lòng chọn ngôn ngữ.");
        if (!"Japanese".equalsIgnoreCase(language) && !"Chinese".equalsIgnoreCase(language)) {
            throw new IllegalArgumentException("My Course chỉ hỗ trợ Tiếng Nhật và Tiếng Trung.");
        }
        String description = required(request, "description", "Vui lòng nhập mô tả khóa học.");
        boolean freeAccess = "on".equalsIgnoreCase(request.getParameter("freeAccess"));
        courseDAO.createCourse(title, language, description, freeAccess);
    }

    private void addLesson(HttpServletRequest request) throws Exception {
        String courseIdParam = required(request, "courseID", "Vui lòng chọn khóa học.");
        int courseID;
        try {
            courseID = Integer.parseInt(courseIdParam);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Khóa học không hợp lệ.");
        }

        Course course = courseDAO.findById(courseID);
        if (course == null) {
            throw new IllegalArgumentException("Không tìm thấy khóa học đã chọn.");
        }

        String lessonTitle = required(request, "lessonTitle", "Vui lòng nhập tên bài học.");
        int lessonID = lessonDAO.createLesson(courseID, lessonTitle);
        lessonDAO.addVocabularyItems(lessonID, parseVocabulary(request.getParameter("vocabularyText")));
    }

    private void generateLessonAI(HttpServletRequest request, User user) throws Exception {
        String courseIdParam = required(request, "aiCourseID", "Vui lòng chọn khóa học để AI thêm bài.");
        int courseID;
        try {
            courseID = Integer.parseInt(courseIdParam);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Khóa học không hợp lệ.");
        }

        Course course = courseDAO.findById(courseID);
        if (course == null) {
            throw new IllegalArgumentException("Không tìm thấy khóa học đã chọn.");
        }

        String topic = required(request, "aiTopic", "Vui lòng nhập chủ đề để AI sinh bài.");
        String level = request.getParameter("aiLevel");
        int vocabCount = parseCount(request.getParameter("aiVocabCount"));

        String prompt = """
            Bạn là mentor thiết kế bài học cho SinoNihon.
            Hãy trả về JSON thuần, không markdown, theo dạng:
            {
              "lessonTitle": "Tên bài học ngắn, dễ nhận diện",
              "vocabulary": [
                {"word":"...", "pronunciation":"...", "meaning":"..."}
              ]
            }
            Chỉ sinh đúng ngôn ngữ của khóa học. Meaning viết bằng tiếng Việt.
        """;

        String userMessage = "Khóa học: " + course.getTitle()
                + "\nNgôn ngữ: " + course.getLanguage()
                + "\nCấp độ: " + (level != null && !level.isBlank() ? level.trim() : "cơ bản")
                + "\nChủ đề bài học: " + topic
                + "\nSố từ vựng: " + vocabCount;

        List<ChatHistory> history = new ArrayList<>();
        history.add(new ChatHistory(user.getUserId(), "my_course_ai_lesson", "USER", userMessage));
        String aiText = AIService.getAIResponse(prompt, history);
        if (AIService.isErrorResponse(aiText)) {
            throw new IllegalArgumentException(aiText);
        }

        JsonObject json = JsonParser.parseString(AIService.cleanModelText(aiText)).getAsJsonObject();
        String lessonTitle = json.has("lessonTitle") && !json.get("lessonTitle").isJsonNull()
                ? json.get("lessonTitle").getAsString().trim()
                : topic.trim();

        List<Vocabulary> items = new ArrayList<>();
        JsonArray vocab = json.has("vocabulary") ? json.getAsJsonArray("vocabulary") : new JsonArray();
        for (JsonElement el : vocab) {
            if (!el.isJsonObject()) {
                continue;
            }
            JsonObject item = el.getAsJsonObject();
            String word = getJsonString(item, "word");
            String pronunciation = getJsonString(item, "pronunciation");
            String meaning = getJsonString(item, "meaning");
            if (!word.isBlank() && !meaning.isBlank()) {
                items.add(new Vocabulary(0, word, meaning, pronunciation));
            }
        }

        if (items.isEmpty()) {
            throw new IllegalArgumentException("AI không trả về từ vựng hợp lệ. Thử đổi chủ đề hoặc cấp độ.");
        }

        int lessonID = lessonDAO.createLesson(courseID, lessonTitle);
        lessonDAO.addVocabularyItems(lessonID, items);
    }

    private int parseCount(String raw) {
        try {
            return Math.max(3, Math.min(30, Integer.parseInt(raw)));
        } catch (Exception e) {
            return 10;
        }
    }

    private String getJsonString(JsonObject obj, String name) {
        return obj.has(name) && !obj.get(name).isJsonNull() ? obj.get(name).getAsString().trim() : "";
    }

    private List<Vocabulary> parseVocabulary(String raw) {
        List<Vocabulary> items = new ArrayList<>();
        if (raw == null || raw.isBlank()) {
            return items;
        }

        String[] lines = raw.split("\\R");
        for (String line : lines) {
            if (line == null || line.isBlank()) {
                continue;
            }
            String[] parts = line.split("\\|", -1);
            String word = parts.length > 0 ? parts[0].trim() : "";
            String pronunciation = parts.length > 1 ? parts[1].trim() : "";
            String meaning = parts.length > 2 ? parts[2].trim() : "";
            if (!word.isEmpty() && !meaning.isEmpty()) {
                items.add(new Vocabulary(0, word, meaning, pronunciation));
            }
        }
        return items;
    }

    private String required(HttpServletRequest request, String name, String message) {
        String value = request.getParameter(name);
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException(message);
        }
        return value.trim();
    }

    private void forwardPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("courses", courseDAO.getAllCourses());
        } catch (Exception e) {
            request.setAttribute("error", "Không thể tải danh sách khóa học.");
        }
        request.getRequestDispatcher("/jsp/course-admin.jsp").forward(request, response);
    }

    private User getStaffUser(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return null;
        }
        User user = (User) session.getAttribute("user");
        String role = user.getRole() != null ? user.getRole() : "";
        if (!"Admin".equalsIgnoreCase(role) && !"Mentor".equalsIgnoreCase(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return null;
        }
        return user;
    }
}
