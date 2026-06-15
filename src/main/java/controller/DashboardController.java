package controller;

import dao.CourseDAO;
import dao.DashboardDAO;
import dao.LessonDAO;
import dao.ServicePackageDAO;
import dao.WalletDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import model.Wallet;

import java.io.IOException;
import java.util.Map;

@WebServlet("/dashboard")
public class DashboardController extends HttpServlet {

    private final DashboardDAO dashboardDAO = new DashboardDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        String msg = request.getParameter("msg");
        String error = request.getParameter("error");
        if ("practice_submitted".equals(msg)) {
            request.setAttribute("flashMessage", "Bài luyện tập đã được gửi thành công.");
            request.setAttribute("flashType", "success");
        } else if ("load_failed".equals(error)) {
            request.setAttribute("flashMessage", "Không thể tải bài kiểm tra. Vui lòng thử lại.");
            request.setAttribute("flashType", "error");
        } else if ("system".equals(error)) {
            request.setAttribute("flashMessage", "Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.");
            request.setAttribute("flashType", "error");
        }

        try {
            Map<String, Integer> dashboardStats = dashboardDAO.getOverviewStats(user.getUserId());
            request.setAttribute("dashboardStats", dashboardStats);
            if ("Admin".equalsIgnoreCase(user.getRole())) {
                request.setAttribute("adminMetrics", dashboardDAO.getAdminMetrics());
            }

            CourseDAO courseDAO = new CourseDAO();
            int courseCount = courseDAO.getAllCourses().size();
            request.setAttribute("dashboardCourseCount", courseCount);

            LessonDAO lessonDAO = new LessonDAO();
            int completed = lessonDAO.countUserCompletedLessons(user.getUserId());
            int totalLessons = lessonDAO.countAllLessons();
            request.setAttribute("dashboardLessonsCompleted", completed);
            request.setAttribute("dashboardLessonsTotal", totalLessons);
            int pct = 0;
            if (totalLessons > 0) {
                pct = Math.min(100, completed * 100 / totalLessons);
            }
            request.setAttribute("dashboardLessonProgressPercent", pct);

            WalletDAO walletDAO = new WalletDAO();
            Wallet wallet = walletDAO.getOrCreateWallet(user.getUserId());
            request.setAttribute("dashboardWalletBalance", wallet.getBalance());

            ServicePackageDAO servicePackageDAO = new ServicePackageDAO();
            request.setAttribute("activeSubscription", servicePackageDAO.getActiveSubscription(user.getUserId()));

            request.setAttribute("dashboardStatsLoaded", Boolean.TRUE);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("dashboardStatsLoaded", Boolean.FALSE);
            request.setAttribute("dashboardCourseCount", 0);
            request.setAttribute("dashboardLessonsCompleted", 0);
            request.setAttribute("dashboardLessonsTotal", 0);
            request.setAttribute("dashboardLessonProgressPercent", 0);
            request.setAttribute("dashboardWalletBalance", 0L);
        }

        request.getRequestDispatcher("/jsp/dashboard.jsp").forward(request, response);
    }
}
