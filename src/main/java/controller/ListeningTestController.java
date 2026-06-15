package controller;

import dao.ListeningAudioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import model.ListeningAudio;
import model.User;
import utils.AccessControl;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@WebServlet("/listening-test")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 20,
        maxRequestSize = 1024 * 1024 * 25
)
public class ListeningTestController extends HttpServlet {

    private static final String UPLOAD_DIR = "uploads/listening";
    private final ListeningAudioDAO listeningAudioDAO = new ListeningAudioDAO();

    private static boolean canManageListening(User user) {
        return user != null
                && ("Admin".equalsIgnoreCase(user.getRole()) || "Mentor".equalsIgnoreCase(user.getRole()));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getLoggedInUser(request, response);
        if (user == null) {
            return;
        }

        String action = request.getParameter("action");
        try {
            if ("upload".equals(action)) {
                if (!canManageListening(user)) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được thêm bài listening.");
                    return;
                }
                request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
                return;
            }

            if ("practice".equals(action)) {
                int audioId = Integer.parseInt(request.getParameter("id"));
                ListeningAudio audio = listeningAudioDAO.getById(audioId);
                List<ListeningAudio> audios = listeningAudioDAO.getAllAudios();
                int audioIndex = -1;
                for (int i = 0; i < audios.size(); i++) {
                    if (audios.get(i).getAudioId() == audioId) {
                        audioIndex = i;
                        break;
                    }
                }
                if (!AccessControl.canAccessIndex(user, audioIndex, AccessControl.FREE_LISTENING_LIMIT)) {
                    request.setAttribute("audios", audios);
                    request.setAttribute("hasPaidAccess", false);
                    request.setAttribute("canManage", canManageListening(user));
                    request.setAttribute("listeningError", "Bài listening này cần đăng ký gói học để mở khóa.");
                    request.getRequestDispatcher("/jsp/listening_test_list.jsp").forward(request, response);
                    return;
                }
                if (audio == null) {
                    response.sendRedirect(request.getContextPath() + "/listening-test");
                    return;
                }
                request.setAttribute("audio", audio);
                request.getRequestDispatcher("/jsp/listening_test_practice.jsp").forward(request, response);
                return;
            }

            List<ListeningAudio> audios = listeningAudioDAO.getAllAudios();
            request.setAttribute("audios", audios);
            request.setAttribute("hasPaidAccess", AccessControl.hasPaidAccess(user));
            request.setAttribute("canManage", canManageListening(user));
            request.getRequestDispatcher("/jsp/listening_test_list.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/listening-test");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User user = getLoggedInUser(request, response);
        if (user == null) {
            return;
        }

        String action = request.getParameter("action");
        if ("delete".equals(action)) {
            handleDelete(request, response, user);
            return;
        }
        if ("deleteAll".equals(action)) {
            handleDeleteAll(request, response, user);
            return;
        }

        if (!"upload".equals(action)) {
            response.sendRedirect(request.getContextPath() + "/listening-test");
            return;
        }

        if (!canManageListening(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được thêm bài listening.");
            return;
        }

        try {
            String title = request.getParameter("title");
            String expectedText = request.getParameter("expectedText");
            String language = request.getParameter("language");
            Part filePart = request.getPart("audioFile");

            if (title == null || title.trim().isEmpty()) {
                request.setAttribute("error", "Vui lòng nhập tiêu đề bài nghe.");
                request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
                return;
            }

            if (!"Japanese".equalsIgnoreCase(language) && !"Chinese".equalsIgnoreCase(language)) {
                request.setAttribute("error", "Listening Test chỉ hỗ trợ Tiếng Nhật và Tiếng Trung.");
                request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
                return;
            }

            if (filePart == null || filePart.getSize() == 0) {
                request.setAttribute("error", "Vui lòng chọn file âm thanh.");
                request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
                return;
            }

            String originalName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String extension = getExtension(originalName);
            if (!isAllowedAudio(extension)) {
                request.setAttribute("error", "Chỉ hỗ trợ file mp3, wav, m4a, ogg.");
                request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
                return;
            }

            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            String storedName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + extension;
            Path target = Paths.get(uploadPath, storedName);
            Files.copy(filePart.getInputStream(), target);

            ListeningAudio audio = new ListeningAudio();
            audio.setUserId(user.getUserId());
            audio.setTitle(title.trim());
            audio.setFilePath(UPLOAD_DIR + "/" + storedName);
            audio.setExpectedText(expectedText != null ? expectedText.trim() : null);
            audio.setLanguage(language.trim());

            listeningAudioDAO.insert(audio);
            response.sendRedirect(request.getContextPath() + "/listening-test");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải file lên. Vui lòng thử lại.");
            request.getRequestDispatcher("/jsp/listening_test_upload.jsp").forward(request, response);
        }
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response, User user) throws IOException {
        if (!canManageListening(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được xóa bài listening.");
            return;
        }

        try {
            int audioId = Integer.parseInt(request.getParameter("id"));
            ListeningAudio audio = listeningAudioDAO.getById(audioId);
            listeningAudioDAO.deleteById(audioId);
            deleteUploadedFile(audio);
            request.getSession().setAttribute("listeningSuccess", "Đã xóa bài Listening Test.");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("listeningError", "Không xóa được bài Listening Test.");
        }
        response.sendRedirect(request.getContextPath() + "/listening-test");
    }

    private void handleDeleteAll(HttpServletRequest request, HttpServletResponse response, User user) throws IOException {
        if (!canManageListening(user)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin và Mentor mới được xóa bài listening.");
            return;
        }

        try {
            List<ListeningAudio> audios = listeningAudioDAO.getAllAudios();
            listeningAudioDAO.deleteAll();
            for (ListeningAudio audio : audios) {
                deleteUploadedFile(audio);
            }
            request.getSession().setAttribute("listeningSuccess", "Đã xóa toàn bộ Listening Test.");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("listeningError", "Không xóa được toàn bộ Listening Test.");
        }
        response.sendRedirect(request.getContextPath() + "/listening-test");
    }

    private void deleteUploadedFile(ListeningAudio audio) {
        if (audio == null || audio.getFilePath() == null) {
            return;
        }
        String filePath = audio.getFilePath();
        if (filePath.startsWith("http://") || filePath.startsWith("https://")) {
            return;
        }
        try {
            Path path = Paths.get(getServletContext().getRealPath(""), filePath);
            Files.deleteIfExists(path);
        } catch (Exception ignored) {
        }
    }

    private boolean isAllowedAudio(String extension) {
        if (extension == null) {
            return false;
        }
        String ext = extension.toLowerCase(Locale.ROOT);
        return ext.equals(".mp3") || ext.equals(".wav") || ext.equals(".m4a") || ext.equals(".ogg");
    }

    private String getExtension(String fileName) {
        int dot = fileName.lastIndexOf('.');
        if (dot < 0) {
            return "";
        }
        return fileName.substring(dot).toLowerCase(Locale.ROOT);
    }

    private User getLoggedInUser(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return null;
        }
        return (User) session.getAttribute("user");
    }
}
