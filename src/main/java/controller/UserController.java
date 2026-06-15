package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.UUID;

@WebServlet("/profile")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 8
)
public class UserController extends HttpServlet {

    private static final String AVATAR_DIR = "uploads/avatars";
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User u = (session != null) ? (User) session.getAttribute("user") : null;

        if (u == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        request.setAttribute("user", u);
        request.getRequestDispatcher("/jsp/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User u = (User) session.getAttribute("user");

        if (u == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        try {
            u.setFullName(request.getParameter("fullname"));
            u.setPhone(request.getParameter("phone"));
            u.setEmail(request.getParameter("email"));

            Part avatarPart = request.getPart("avatarFile");
            if (avatarPart != null && avatarPart.getSize() > 0) {
                String avatarPath = saveAvatar(avatarPart);
                if (avatarPath != null) {
                    u.setAvatar(avatarPath);
                }
            }

            userDAO.updateProfile(u);
            session.setAttribute("user", u);

            request.setAttribute("success", true);

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("user", u);
        request.getRequestDispatcher("/jsp/profile.jsp").forward(request, response);
    }

    private String saveAvatar(Part avatarPart) throws IOException {
        String submitted = Paths.get(avatarPart.getSubmittedFileName()).getFileName().toString();
        String extension = getExtension(submitted);
        if (!isAllowedImage(extension)) {
            return null;
        }

        String uploadPath = getServletContext().getRealPath("") + File.separator + AVATAR_DIR;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        String storedName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + extension;
        Path target = Paths.get(uploadPath, storedName);
        Files.copy(avatarPart.getInputStream(), target);
        return AVATAR_DIR + "/" + storedName;
    }

    private static boolean isAllowedImage(String extension) {
        String ext = extension != null ? extension.toLowerCase(Locale.ROOT) : "";
        return ext.equals(".jpg") || ext.equals(".jpeg") || ext.equals(".png")
                || ext.equals(".webp") || ext.equals(".gif");
    }

    private static String getExtension(String fileName) {
        int dot = fileName.lastIndexOf('.');
        return dot >= 0 ? fileName.substring(dot).toLowerCase(Locale.ROOT) : "";
    }
}
