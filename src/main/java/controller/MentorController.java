package controller;

import dao.MentorDAO;
import dao.MentorBookingDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/mentor")
public class MentorController extends HttpServlet {

    private final MentorDAO mentorDAO = new MentorDAO();
    private final MentorBookingDAO mentorBookingDAO = new MentorBookingDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            String id = request.getParameter("id");

            // ===== XEM CHI TIẾT MENTOR =====
            if (id != null) {

                User mentor = mentorDAO.getMentorByID(Integer.parseInt(id));

                if (mentor == null) {
                    response.sendRedirect(request.getContextPath() + "/mentor");
                    return;
                }

                request.setAttribute("mentor", mentor);
                if ("1".equals(request.getParameter("booked"))) {
                    request.setAttribute("bookingSuccess", "Đã gửi lịch hẹn 1 giờ mentor miễn phí. Mentor sẽ liên hệ xác nhận.");
                }
                request.getRequestDispatcher("/jsp/mentor_detail.jsp")
                        .forward(request, response);
            }

            // ===== HIỂN THỊ DANH SÁCH MENTOR =====
            else {

                List<User> list = mentorDAO.getAllMentors();

                request.setAttribute("list", list);
                request.getRequestDispatcher("/jsp/mentor_list.jsp")
                        .forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();

            // lỗi thì về trang chính tránh trắng màn hình
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        if (!"book".equals(request.getParameter("action"))) {
            response.sendRedirect(request.getContextPath() + "/mentor");
            return;
        }

        try {
            int mentorId = Integer.parseInt(request.getParameter("mentorId"));
            String goal = request.getParameter("goal");
            String preferredTime = request.getParameter("preferredTime");
            String note = request.getParameter("note");

            mentorBookingDAO.createBooking(
                    user.getUserId(),
                    mentorId,
                    goal != null ? goal.trim() : "",
                    preferredTime != null ? preferredTime.trim() : "",
                    note != null ? note.trim() : "");

            response.sendRedirect(request.getContextPath() + "/mentor?id=" + mentorId + "&booked=1");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/mentor");
        }
    }
}
