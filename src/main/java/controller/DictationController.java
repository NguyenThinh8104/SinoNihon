package controller;

import com.google.gson.JsonObject;
import dao.DictationDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.DictationSentence;
import model.DictationVideo;
import model.User;
import utils.AccessControl;
import utils.DictationAnswerChecker;

import java.io.IOException;
import java.util.List;
import java.util.Set;

@WebServlet("/dictation")
public class DictationController extends HttpServlet {

    private final DictationDAO dictationDAO = new DictationDAO();

    private static boolean canManageDictation(User user) {
        return user != null
                && ("Admin".equalsIgnoreCase(user.getRole()) || "Mentor".equalsIgnoreCase(user.getRole()));
    }

    private User requireLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return null;
        }
        return (User) session.getAttribute("user");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        User user = requireLogin(request, response);
        if (user == null) return;

        String action = request.getParameter("action");

        try {
            if ("practice".equals(action)) {
                int videoId = Integer.parseInt(request.getParameter("id"));
                DictationVideo video = dictationDAO.getVideoById(videoId);
                List<DictationVideo> videos = dictationDAO.getAllVideos();
                int videoIndex = -1;
                for (int i = 0; i < videos.size(); i++) {
                    if (videos.get(i).getVideoId() == videoId) {
                        videoIndex = i;
                        break;
                    }
                }
                if (!AccessControl.canAccessIndex(user, videoIndex, AccessControl.FREE_DICTATION_LIMIT)) {
                    request.setAttribute("videos", videos);
                    request.setAttribute("canManage", canManageDictation(user));
                    request.setAttribute("hasPaidAccess", false);
                    request.setAttribute("dictationError", "Bài dictation này cần đăng ký gói học để mở khóa.");
                    request.getRequestDispatcher("/jsp/dictation_list.jsp").forward(request, response);
                    return;
                }
                List<DictationSentence> sentences = dictationDAO.getSentencesByVideo(videoId);

                if (video != null) {
                    Set<Integer> completedIds = dictationDAO.getCompletedSentenceIds(user.getUserId(), videoId);
                    request.setAttribute("video", video);
                    request.setAttribute("sentences", sentences);
                    request.setAttribute("completedIds", completedIds);
                    request.getRequestDispatcher("/jsp/dictation_exercise.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/dictation");
                }
            } else if ("add".equals(action)) {
                if (!canManageDictation(user)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được thêm bài dictation.");
                    return;
                }
                request.getRequestDispatcher("/jsp/dictation_add.jsp").forward(request, response);
            } else {
                List<DictationVideo> videos = dictationDAO.getAllVideos();
                request.setAttribute("videos", videos);
                request.setAttribute("canManage", canManageDictation(user));
                request.setAttribute("hasPaidAccess", AccessControl.hasPaidAccess(user));
                request.getRequestDispatcher("/jsp/dictation_list.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("System Error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("markDone".equals(action)) {
            handleMarkDone(request, response);
        } else if ("check".equals(action)) {
            handleCheckAnswer(request, response);
        } else if ("save".equals(action)) {
            handleSave(request, response);
        } else if ("delete".equals(action)) {
            handleDelete(request, response);
        } else if ("deleteAll".equals(action)) {
            handleDeleteAll(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Action không hợp lệ.");
        }
    }

    private void handleMarkDone(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            HttpSession session = request.getSession(false);
            User user = session != null ? (User) session.getAttribute("user") : null;
            int sentenceId = Integer.parseInt(request.getParameter("sentenceId"));

            if (user != null) {
                dictationDAO.markSentenceCompleted(user.getUserId(), sentenceId);
                response.setStatus(HttpServletResponse.SC_OK);
            } else {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void handleCheckAnswer(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        JsonObject json = new JsonObject();
        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("user") == null) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                json.addProperty("correct", false);
                json.addProperty("message", "Vui lòng đăng nhập.");
                response.getWriter().print(json);
                return;
            }

            int sentenceId = Integer.parseInt(request.getParameter("sentenceId"));
            String userAnswer = request.getParameter("answer");
            if (userAnswer == null) userAnswer = "";

            DictationSentence sentence = dictationDAO.getSentenceById(sentenceId);
            if (sentence == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                json.addProperty("correct", false);
                json.addProperty("message", "Không tìm thấy câu hỏi.");
                response.getWriter().print(json);
                return;
            }

            boolean correct = DictationAnswerChecker.isCorrect(sentence.getOriginalText(), userAnswer);
            json.addProperty("correct", correct);
            if (correct) {
                json.addProperty("message", "Chính xác!");
            } else if (userAnswer.trim().isEmpty()) {
                json.addProperty("message", "Hãy nhập đáp án trước khi kiểm tra.");
            } else {
                double sim = DictationAnswerChecker.similarity(
                        DictationAnswerChecker.normalize(sentence.getOriginalText()),
                        DictationAnswerChecker.normalize(userAnswer));
                if (sim >= 0.75) {
                    json.addProperty("message", "Gần đúng rồi — kiểm tra lại chính tả hoặc dấu câu.");
                    json.addProperty("near", true);
                } else {
                    json.addProperty("message", "Chưa đúng — nghe lại đoạn và thử lại.");
                }
            }
            response.getWriter().print(json);
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            json.addProperty("correct", false);
            json.addProperty("message", "Lỗi hệ thống.");
            response.getWriter().print(json);
        }
    }

    private void handleSave(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        User user = requireLogin(request, response);
        if (user == null) return;

        if (!canManageDictation(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được thêm bài dictation.");
            return;
        }

        try {
            String youtubeId = extractYoutubeId(request.getParameter("youtubeId"));
            String title = request.getParameter("title");
            String language = request.getParameter("language");

            String[] startTimes = request.getParameterValues("startTime");
            String[] endTimes = request.getParameterValues("endTime");
            String[] originalTexts = request.getParameterValues("originalText");
            String[] meanings = request.getParameterValues("meaning");

            if (youtubeId == null || youtubeId.isBlank() || title == null || title.isBlank()) {
                request.setAttribute("error", "Vui lòng nhập YouTube ID và tiêu đề.");
                request.getRequestDispatcher("/jsp/dictation_add.jsp").forward(request, response);
                return;
            }
            if (startTimes == null || startTimes.length == 0) {
                request.setAttribute("error", "Cần ít nhất một đoạn (câu) trong video.");
                request.getRequestDispatcher("/jsp/dictation_add.jsp").forward(request, response);
                return;
            }

            int videoId = dictationDAO.createVideo(youtubeId.trim(), title.trim(),
                    language != null ? language.trim() : "Chinese");

            for (int i = 0; i < startTimes.length; i++) {
                String orig = originalTexts != null && i < originalTexts.length ? originalTexts[i] : "";
                if (orig == null || orig.isBlank()) continue;

                double start = Double.parseDouble(startTimes[i].trim());
                double end = Double.parseDouble(endTimes[i].trim());
                String meaning = meanings != null && i < meanings.length ? meanings[i] : null;

                dictationDAO.createSentence(videoId, start, end, orig.trim(), meaning != null ? meaning.trim() : null);
            }

            request.getSession().setAttribute("dictationSuccess", "Đã thêm bài dictation thành công!");
            response.sendRedirect(request.getContextPath() + "/dictation");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi lưu bài: " + e.getMessage());
            request.getRequestDispatcher("/jsp/dictation_add.jsp").forward(request, response);
        }
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = requireLogin(request, response);
        if (user == null) return;
        if (!canManageDictation(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được xóa bài dictation.");
            return;
        }

        try {
            int videoId = Integer.parseInt(request.getParameter("id"));
            dictationDAO.deleteVideo(videoId);
            request.getSession().setAttribute("dictationSuccess", "Đã xóa bài dictation.");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("dictationError", "Không xóa được bài dictation.");
        }
        response.sendRedirect(request.getContextPath() + "/dictation");
    }

    private void handleDeleteAll(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = requireLogin(request, response);
        if (user == null) return;
        if (!canManageDictation(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được xóa bài dictation.");
            return;
        }

        try {
            dictationDAO.deleteAllVideos();
            request.getSession().setAttribute("dictationSuccess", "Đã xóa toàn bộ Dictation.");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("dictationError", "Không xóa được toàn bộ Dictation.");
        }
        response.sendRedirect(request.getContextPath() + "/dictation");
    }

    /** Hỗ trợ dán cả URL YouTube hoặc chỉ ID. */
    private static String extractYoutubeId(String input) {
        if (input == null) return "";
        input = input.trim();
        if (input.contains("youtu.be/")) {
            int i = input.indexOf("youtu.be/") + 9;
            String id = input.substring(i);
            int q = id.indexOf('?');
            return q > 0 ? id.substring(0, q) : id;
        }
        if (input.contains("v=")) {
            int i = input.indexOf("v=") + 2;
            String id = input.substring(i);
            int amp = id.indexOf('&');
            return amp > 0 ? id.substring(0, amp) : id;
        }
        if (input.contains("/embed/")) {
            int i = input.indexOf("/embed/") + 7;
            String id = input.substring(i);
            int q = id.indexOf('?');
            return q > 0 ? id.substring(0, q) : id;
        }
        return input;
    }
}
