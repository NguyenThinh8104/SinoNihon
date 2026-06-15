package controller;

import dao.CourseDAO;
import dao.LessonDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Course;
import model.User;
import utils.AccessControl;

import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/courses")
public class CourseController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        try {
            CourseDAO courseDAO = new CourseDAO();
            List<Course> courses = courseDAO.getAllCourses();
            String languageFilter = request.getParameter("language");
            if (languageFilter != null && !languageFilter.isBlank()) {
                courses.removeIf(c -> c.getLanguage() == null || !languageFilter.equalsIgnoreCase(c.getLanguage()));
            }
            request.setAttribute("courses", courses);
            request.setAttribute("selectedLanguage", languageFilter != null ? languageFilter : "");

            LessonDAO lessonDAO = new LessonDAO();
            Map<Integer, Integer> lessonTotalByCourse = new HashMap<>();
            Map<Integer, Integer> lessonDoneByCourse = new HashMap<>();

            User user = (User) session.getAttribute("user");
            request.setAttribute("hasPaidAccess", AccessControl.hasPaidAccess(user));
            for (Course c : courses) {
                int cid = c.getCourseID();
                int total = lessonDAO.totalLesson(cid);
                lessonTotalByCourse.put(cid, total);
                lessonDoneByCourse.put(cid, lessonDAO.countCompleted(user.getUserId(), cid));
            }
            request.setAttribute("courseLessonTotals", lessonTotalByCourse);
            request.setAttribute("courseLessonCompleted", lessonDoneByCourse);

            request.getRequestDispatcher("/jsp/courses.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("courses", Collections.emptyList());
            request.setAttribute("coursesError", "Không thể tải danh sách khóa học. Vui lòng thử lại sau.");
            request.setAttribute("courseLessonTotals", Collections.emptyMap());
            request.setAttribute("courseLessonCompleted", Collections.emptyMap());
            request.getRequestDispatcher("/jsp/courses.jsp").forward(request, response);
        }
    }
}
