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
import model.Lesson;
import model.User;
import utils.AccessControl;

import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet("/course-detail")
public class CourseDetailController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/courses");
            return;
        }

        int courseID;
        try {
            courseID = Integer.parseInt(idParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/courses");
            return;
        }

        User user = (User) session.getAttribute("user");

        if ("1".equals(request.getParameter("completed"))) {
            request.setAttribute("flashMessage", "Đã lưu hoàn thành bài học.");
            request.setAttribute("flashType", "success");
        } else if ("save".equals(request.getParameter("error"))) {
            request.setAttribute("flashMessage", "Không lưu được tiến độ. Vui lòng thử lại.");
            request.setAttribute("flashType", "error");
        }

        try {
            CourseDAO courseDAO = new CourseDAO();
            Course course = courseDAO.findById(courseID);
            if (course == null) {
                request.setAttribute("lessonList", Collections.<Lesson>emptyList());
                request.setAttribute("courseID", courseID);
                request.setAttribute("courseDetailError", "Không tìm thấy khóa học.");
                request.getRequestDispatcher("/jsp/course-detail.jsp").forward(request, response);
                return;
            }

            List<Course> allCourses = courseDAO.getAllCourses();
            if (!AccessControl.isCourseFree(course) && !AccessControl.hasPaidAccess(user)) {
                request.setAttribute("courses", allCourses);
                request.setAttribute("coursesError", "Khóa học này cần đăng ký gói học để mở đầy đủ.");
                request.setAttribute("lockedCourseId", courseID);
                request.setAttribute("hasPaidAccess", false);
                request.getRequestDispatcher("/jsp/courses.jsp").forward(request, response);
                return;
            }

            LessonDAO lessonDAO = new LessonDAO();
            List<Lesson> lessons = lessonDAO.getLessonsByCourse(courseID);

            Set<Integer> completedIds = new HashSet<>();
            try {
                completedIds = lessonDAO.getCompletedLessonIdsForCourse(user.getUserId(), courseID);
            } catch (Exception progressEx) {
                progressEx.printStackTrace();
                request.setAttribute("flashMessage", "Đã tải bài học nhưng không đọc được tiến độ.");
                request.setAttribute("flashType", "error");
            }

            Map<Integer, Boolean> completedByLesson = new HashMap<>();
            for (Lesson le : lessons) {
                completedByLesson.put(le.getLessonID(), completedIds.contains(le.getLessonID()));
            }

            int total = lessons.size();
            int done = 0;
            for (Lesson le : lessons) {
                if (completedIds.contains(le.getLessonID())) {
                    done++;
                }
            }
            int pct = total > 0 ? Math.min(100, done * 100 / total) : 0;

            request.setAttribute("course", course);
            request.setAttribute("lessonList", lessons);
            request.setAttribute("courseID", courseID);
            request.setAttribute("lessonCompletedMap", completedByLesson);
            request.setAttribute("courseLessonsDone", done);
            request.setAttribute("courseLessonsTotal", total);
            request.setAttribute("courseProgressPercent", pct);

            request.getRequestDispatcher("/jsp/course-detail.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("lessonList", Collections.<Lesson>emptyList());
            request.setAttribute("courseID", courseID);
            request.setAttribute("courseDetailError", "Không thể tải danh sách bài học.");
            request.setAttribute("lessonCompletedMap", Collections.emptyMap());
            request.setAttribute("courseLessonsDone", 0);
            request.setAttribute("courseLessonsTotal", 0);
            request.setAttribute("courseProgressPercent", 0);
            request.getRequestDispatcher("/jsp/course-detail.jsp").forward(request, response);
        }
    }
}
