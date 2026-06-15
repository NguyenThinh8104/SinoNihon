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
import model.Vocabulary;

import java.io.IOException;
import java.util.Collections;
import java.util.List;

@WebServlet("/lesson")
public class LessonController extends HttpServlet {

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

        int lessonID;
        try {
            lessonID = Integer.parseInt(idParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/courses");
            return;
        }

        String courseIdParam = request.getParameter("courseID");
        int courseID = 0;
        if (courseIdParam != null && !courseIdParam.isBlank()) {
            try {
                courseID = Integer.parseInt(courseIdParam.trim());
            } catch (NumberFormatException ignored) {
                courseID = 0;
            }
        }

        User user = (User) session.getAttribute("user");

        try {
            LessonDAO dao = new LessonDAO();
            Lesson lesson = dao.findLessonById(lessonID);
            if (lesson == null) {
                response.sendRedirect(request.getContextPath() + "/courses");
                return;
            }
            if (courseID <= 0) {
                courseID = lesson.getCourseID();
            }

            List<Vocabulary> vocab = dao.getVocabularyByLesson(lessonID);
            boolean completed = dao.isLessonCompleted(user.getUserId(), lessonID);

            String courseTitle = null;
            Course course = new CourseDAO().findById(courseID);
            if (course != null) {
                courseTitle = course.getTitle();
            }

            request.setAttribute("lessonID", lessonID);
            request.setAttribute("courseID", courseID);
            request.setAttribute("courseTitle", courseTitle);
            request.setAttribute("lessonTitle", lesson.getTitle());
            request.setAttribute("vocabList", vocab != null ? vocab : Collections.emptyList());
            request.setAttribute("lessonCompleted", completed);

            request.getRequestDispatcher("/jsp/lesson.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            if (courseID > 0) {
                response.sendRedirect(request.getContextPath() + "/course-detail?id=" + courseID);
            } else {
                response.sendRedirect(request.getContextPath() + "/courses");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String lessonIdParam = request.getParameter("lessonID");
        if (lessonIdParam == null || lessonIdParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/courses");
            return;
        }

        int lessonID;
        try {
            lessonID = Integer.parseInt(lessonIdParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/courses");
            return;
        }

        int courseID = 0;
        String courseIdParam = request.getParameter("courseID");
        if (courseIdParam != null && !courseIdParam.isBlank()) {
            try {
                courseID = Integer.parseInt(courseIdParam.trim());
            } catch (NumberFormatException ignored) {
                courseID = 0;
            }
        }

        User user = (User) session.getAttribute("user");
        LessonDAO dao = new LessonDAO();

        try {
            Lesson lesson = dao.findLessonById(lessonID);
            if (lesson == null) {
                response.sendRedirect(request.getContextPath() + "/courses");
                return;
            }
            if (courseID <= 0) {
                courseID = lesson.getCourseID();
            }

            dao.markLessonDone(user.getUserId(), lessonID);
            response.sendRedirect(
                    request.getContextPath() + "/course-detail?id=" + courseID + "&completed=1");
        } catch (Exception e) {
            e.printStackTrace();
            if (courseID > 0) {
                response.sendRedirect(
                        request.getContextPath() + "/course-detail?id=" + courseID + "&error=save");
            } else {
                response.sendRedirect(request.getContextPath() + "/courses");
            }
        }
    }
}
