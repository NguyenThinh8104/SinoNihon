package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;
import utils.MailService;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@WebServlet("/auth")
public class AuthController extends HttpServlet {

    private static final String COOKIE_REMEMBER_USER = "sinonihon_remember_user";
    private static final int REMEMBER_DAYS = 30;

    private final UserDAO userDAO = new UserDAO();
    private static final ExecutorService EMAIL_EXECUTOR = Executors.newCachedThreadPool(r -> {
        Thread t = new Thread(r, "sinonihon-mail");
        t.setDaemon(true);
        return t;
    });

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if ("forgot".equals(action)) {
            request.getRequestDispatcher("/jsp/forgot-password.jsp").forward(request, response);
            return;
        }
        if ("reset".equals(action)) {
            request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
            return;
        }
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("register".equals(action)) {
                handleRegister(request, response);
            } else if ("login".equals(action)) {
                handleLogin(request, response);
            } else if ("forgot".equals(action)) {
                handleForgotPassword(request, response);
            } else if ("reset".equals(action)) {
                handleResetPassword(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            }
        } catch (Exception e) {
            if (e.getMessage() != null && e.getMessage().contains("duplicate")) {
                response.sendRedirect(request.getContextPath() + "/jsp/register.jsp?error=duplicate");
            } else {
                e.printStackTrace();
                if ("login".equals(action)) {
                    request.setAttribute("loginError", "Sai tài khoản hoặc mật khẩu");
                    request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
                } else if ("forgot".equals(action)) {
                    request.setAttribute("error", "Lỗi hệ thống. Vui lòng thử lại sau.");
                    request.getRequestDispatcher("/jsp/forgot-password.jsp").forward(request, response);
                } else if ("reset".equals(action)) {
                    request.setAttribute("error", "Lỗi hệ thống. Vui lòng thử lại sau.");
                    request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/jsp/register.jsp?error=system");
                }
            }
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response) throws Exception {
        User u = new User();
        u.setUsername(request.getParameter("username"));
        u.setPassword(request.getParameter("password"));
        u.setFullName(request.getParameter("fullname"));
        u.setPhone(request.getParameter("phone"));
        u.setEmail(request.getParameter("email"));
        userDAO.register(u);
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp?register=success&newUser=1");
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        boolean rememberMe = "on".equals(request.getParameter("rememberMe"));

        User u = userDAO.login(username, password);

        if (u != null) {
            saveRememberMeCookie(request, response, rememberMe, username);

            HttpSession session = request.getSession();
            session.setAttribute("user", u);
            session.setAttribute("userID", u.getUserId());
            if ("1".equals(request.getParameter("newUser"))) {
                session.setAttribute("showNewUserFlow", Boolean.TRUE);
            }

            try {
                dao.ChatDAO chatDAO = new dao.ChatDAO();
                chatDAO.clearHistory(u.getUserId());
            } catch (Exception e) {
                e.printStackTrace();
            }

            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("loginError", "Sai tài khoản hoặc mật khẩu");
            request.setAttribute("typedUsername", username);
            request.setAttribute("rememberMe", rememberMe);
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
        }
    }

    private void handleForgotPassword(HttpServletRequest request, HttpServletResponse response)
            throws Exception, ServletException, IOException {

        String email = request.getParameter("email");
        if (email == null || email.isBlank()) {
            request.setAttribute("error", "Vui lòng nhập email đã đăng ký.");
            request.getRequestDispatcher("/jsp/forgot-password.jsp").forward(request, response);
            return;
        }

        User user = userDAO.findByEmail(email.trim());
        // Không tiết lộ email có tồn tại hay không (bảo mật)
        if (user != null) {
            String otp = generateOtp();
            userDAO.savePasswordResetOtp(user.getUserId(), otp);

            // Gửi email nền — không chặn request (Gmail SMTP thường mất 2–5 giây)
            final String toEmail = user.getEmail();
            final String fullName = user.getFullName();
            final String otpCode = otp;
            final HttpSession mailSession = request.getSession();
            EMAIL_EXECUTOR.submit(() -> {
                boolean sent = MailService.sendOtpEmail(toEmail, fullName, otpCode);
                if (!sent) {
                    mailSession.setAttribute("devOtp", otpCode);
                }
            });
        }

        response.sendRedirect(request.getContextPath() + "/auth?action=reset&email="
                + java.net.URLEncoder.encode(email.trim(), "UTF-8") + "&sent=1");
    }

    private void handleResetPassword(HttpServletRequest request, HttpServletResponse response)
            throws Exception, ServletException, IOException {

        String email = request.getParameter("email");
        String otp = request.getParameter("otp");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (email == null || email.isBlank() || otp == null || otp.isBlank()) {
            request.setAttribute("error", "Vui lòng nhập email và mã OTP.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
            return;
        }

        if (newPassword == null || newPassword.length() < 4) {
            request.setAttribute("error", "Mật khẩu mới phải có ít nhất 4 ký tự.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("error", "Mật khẩu xác nhận không khớp.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
            return;
        }

        int userId = userDAO.verifyPasswordResetOtp(email.trim(), otp.trim());
        if (userId < 0) {
            request.setAttribute("error", "Mã OTP không đúng hoặc đã hết hạn.");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/jsp/reset-password.jsp").forward(request, response);
            return;
        }

        userDAO.changePassword(userId, newPassword);
        userDAO.clearPasswordResetOtp(userId);
        request.getSession().removeAttribute("devOtp");

        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp?reset=success");
    }

    private void saveRememberMeCookie(HttpServletRequest request, HttpServletResponse response,
                                      boolean remember, String username) {
        Cookie cookie = new Cookie(COOKIE_REMEMBER_USER, remember ? username : "");
        cookie.setMaxAge(remember ? REMEMBER_DAYS * 24 * 60 * 60 : 0);
        cookie.setPath(getCookiePath(request));
        cookie.setHttpOnly(true);
        response.addCookie(cookie);
    }

    static String getRememberedUsername(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if (COOKIE_REMEMBER_USER.equals(c.getName()) && c.getValue() != null && !c.getValue().isBlank()) {
                return c.getValue();
            }
        }
        return null;
    }

    private static String getCookiePath(HttpServletRequest request) {
        String ctx = request.getContextPath();
        return (ctx == null || ctx.isEmpty()) ? "/" : ctx;
    }

    private static String generateOtp() {
        SecureRandom rnd = new SecureRandom();
        int code = 100000 + rnd.nextInt(900000);
        return String.valueOf(code);
    }
}
