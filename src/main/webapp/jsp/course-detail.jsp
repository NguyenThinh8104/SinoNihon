<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, model.Lesson, model.Course" %>
<%
    List<Lesson> lessons = (List<Lesson>) request.getAttribute("lessonList");
    Course course = (Course) request.getAttribute("course");
    Map<Integer, Boolean> completedMap = (Map<Integer, Boolean>) request.getAttribute("lessonCompletedMap");
    Integer doneObj = (Integer) request.getAttribute("courseLessonsDone");
    Integer totalObj = (Integer) request.getAttribute("courseLessonsTotal");
    Integer pctObj = (Integer) request.getAttribute("courseProgressPercent");
    int done = doneObj != null ? doneObj : 0;
    int total = totalObj != null ? totalObj : (lessons != null ? lessons.size() : 0);
    int pct = pctObj != null ? pctObj : 0;
    String flashMessage = (String) request.getAttribute("flashMessage");
    String flashType = (String) request.getAttribute("flashType");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Vào học | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #111827; }
        .page-shell { max-width: 1180px; margin: 0 auto; }
        .page-header {
            border: 1px solid #e5e7eb; border-radius: 8px; padding: 24px; margin-bottom: 18px;
            background: #fff; box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
        }
        .top-row { display: grid; grid-template-columns: minmax(0, 1fr) auto; align-items: start; gap: 28px; margin-bottom: 20px; }
        .eyebrow { color: #6b7280; font-size: 12px; font-weight: 800; letter-spacing: 1px; text-transform: uppercase; margin-bottom: 8px; }
        h2 { margin: 0 0 8px; font-size: 26px; }
        .course-desc { margin: 0; color: #4b5563; line-height: 1.6; max-width: 760px; }
        .header-actions { display: flex; justify-content: flex-end; padding-top: 2px; padding-right: 10px; }
        .btn-back {
            display: inline-flex; align-items: center; justify-content: center; min-height: 42px; padding: 10px 18px;
            border-radius: 8px; background: #ffffff; color: #111827; text-decoration: none; font-weight: 800; white-space: nowrap;
            border: 1px solid #d1d5db;
            box-shadow: 0 4px 10px rgba(15, 23, 42, 0.05);
        }
        .btn-back:hover { background: #e5e7eb; }
        .progress-block { max-width: 100%; }
        .progress-row { display: flex; justify-content: space-between; align-items: center; color: #6b7280; font-size: 13px; font-weight: 800; margin-bottom: 8px; padding-right: 10px; }
        .progress-row .pct-label { color: #111827; }
        .progress-track { height: 9px; background: #eef2f7; border-radius: 999px; overflow: hidden; }
        .progress-fill { height: 100%; background: #059669; border-radius: inherit; }
        .alert { padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 18px; font-weight: 600; }
        .alert-success { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .alert-error { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .lesson-list { display: grid; gap: 12px; }
        .lesson-item {
            background: #ffffff; border: 1px solid #e5e7eb; padding: 16px; border-radius: 8px;
            display: grid; grid-template-columns: 48px minmax(0, 1fr) auto; align-items: center; gap: 14px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04); transition: border-color 0.2s, transform 0.2s, box-shadow 0.2s;
        }
        .lesson-item:hover { border-color: #c7d2fe; transform: translateY(-1px); box-shadow: 0 8px 18px rgba(67, 56, 202, 0.10); }
        .lesson-number {
            width: 44px; height: 44px; border-radius: 8px; display: flex; align-items: center; justify-content: center;
            background: #eff6ff; color: #1d4ed8; font-weight: 800;
        }
        .lesson-item.done .lesson-number { background: #ecfdf5; color: #047857; }
        .lesson-title { margin: 0 0 4px; font-size: 16px; font-weight: 800; }
        .lesson-status { color: #6b7280; font-size: 13px; font-weight: 600; }
        .btn-learn {
            display: inline-flex; align-items: center; justify-content: center; min-height: 40px; min-width: 116px;
            text-decoration: none; background: #111827; color: white; padding: 9px 14px; border-radius: 8px;
            font-weight: 800; font-size: 14px;
        }
        .btn-learn:hover { background: #1d4ed8; }
        .empty { color: #6b7280; border: 1px dashed #d1d5db; border-radius: 8px; padding: 28px; }
        @media (max-width: 720px) {
            body { padding: 16px; }
            .top-row { grid-template-columns: 1fr; }
            .header-actions { padding-right: 0; }
            .btn-back { width: 100%; }
            .lesson-item { grid-template-columns: 44px minmax(0, 1fr); }
            .btn-learn { grid-column: 1 / -1; width: 100%; }
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page-shell">
    <% if (flashMessage != null) { %>
    <div class="alert alert-<%= "success".equalsIgnoreCase(flashType) ? "success" : "error" %>"><%= flashMessage %></div>
    <% } %>

    <section class="page-header">
        <div class="top-row">
            <div>
                <div class="eyebrow">Học theo lộ trình đầy đủ</div>
                <h2><%= course != null ? course.getTitle() : "Nội dung khóa học" %></h2>
                <p class="course-desc"><%= course != null && course.getDescription() != null ? course.getDescription() : "Hoàn thành từng bài theo thứ tự để hệ thống ghi nhận tiến độ học tập." %></p>
            </div>
            <div class="header-actions">
                <a class="btn-back" href="courses">Quay lại My Course</a>
            </div>
        </div>
        <div class="progress-block">
            <div class="progress-row">
                <span>Đã hoàn thành <%= done %>/<%= total %> bài</span>
                <span class="pct-label"><%= pct %>%</span>
            </div>
            <div class="progress-track"><div class="progress-fill" style="width:<%= pct %>%"></div></div>
        </div>
    </section>

    <div class="lesson-list">
        <% if (lessons != null && !lessons.isEmpty()) {
            int index = 1;
            for (Lesson lesson : lessons) {
                boolean isDone = completedMap != null && Boolean.TRUE.equals(completedMap.get(lesson.getLessonID()));
        %>
        <article class="lesson-item <%= isDone ? "done" : "" %>">
            <div class="lesson-number"><%= isDone ? "✓" : index %></div>
            <div>
                <p class="lesson-title"><%= lesson.getTitle() %></p>
                <p class="lesson-status"><%= isDone ? "Đã hoàn thành" : "Sẵn sàng học" %></p>
            </div>
            <a class="btn-learn" href="lesson?id=<%= lesson.getLessonID() %>&courseID=<%= lesson.getCourseID() %>"><%= isDone ? "Ôn lại" : "Bắt đầu" %></a>
        </article>
        <%      index++;
            }
        } else { %>
        <div class="empty">Khóa học này chưa có bài học nào. Admin hoặc Mentor có thể thêm bài từ mục Add My Course.</div>
        <% } %>
    </div>
</div>
</body>
</html>
