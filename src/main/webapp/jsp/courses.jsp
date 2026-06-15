<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, model.Course, model.User" %>
<%!
    private boolean isFreeCourse(Object course) {
        if (course == null) {
            return false;
        }
        try {
            Object value = course.getClass().getMethod("isFreeAccess").invoke(course);
            return Boolean.TRUE.equals(value);
        } catch (Exception ignored) {
            return false;
        }
    }
%>
<%
    List<Course> list = (List<Course>) request.getAttribute("courses");
    Map<Integer, Integer> totals = (Map<Integer, Integer>) request.getAttribute("courseLessonTotals");
    Map<Integer, Integer> completed = (Map<Integer, Integer>) request.getAttribute("courseLessonCompleted");
    User currentUser = (User) session.getAttribute("user");
    String role = currentUser != null && currentUser.getRole() != null ? currentUser.getRole() : "";
    boolean isStaff = "Admin".equalsIgnoreCase(role) || "Mentor".equalsIgnoreCase(role);
    boolean hasPaidAccess = Boolean.TRUE.equals(request.getAttribute("hasPaidAccess"));
    String selectedLanguage = request.getAttribute("selectedLanguage") != null ? (String) request.getAttribute("selectedLanguage") : "";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>My Course | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { margin: 0; font-family: 'Inter', sans-serif; background: #ffffff; color: #111827; padding: 24px; }
        .page-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 18px; margin-bottom: 22px; }
        .page-header h2 { margin: 0 0 6px; font-size: 26px; }
        .page-header p { margin: 0; color: #6b7280; line-height: 1.6; }
        .admin-link {
            display: inline-flex; align-items: center; justify-content: center; min-height: 40px;
            padding: 10px 14px; border-radius: 8px; background: #111827; color: #fff;
            text-decoration: none; font-weight: 700; font-size: 14px;
        }
        .admin-link:hover { background: red; }
        .course-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(310px, 1fr)); gap: 18px; }
        .course-card {
            background: #ffffff; border: 1px solid #e5e7eb; border-radius: 8px; padding: 20px;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06); display: flex; flex-direction: column;
            min-height: 250px; transition: border-color 0.2s, box-shadow 0.2s, transform 0.2s;
        }
        .course-card:hover { border-color: #c7d2fe; box-shadow: 0 10px 24px rgba(67, 56, 202, 0.12); transform: translateY(-2px); }
        .course-meta { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 12px; }
        .language { border-radius: 999px; background: #eff6ff; color: #1d4ed8; padding: 5px 10px; font-size: 12px; font-weight: 800; }
        .lesson-count { color: #6b7280; font-size: 13px; font-weight: 600; }
        .course-title { margin: 0 0 10px; font-size: 19px; line-height: 1.35; }
        .course-desc { color: #4b5563; line-height: 1.6; font-size: 14px; flex: 1; margin: 0 0 18px; }
        .progress-row { display: flex; align-items: center; justify-content: space-between; color: #6b7280; font-size: 12px; font-weight: 700; margin-bottom: 8px; }
        .progress-track { height: 8px; background: #eef2f7; border-radius: 999px; overflow: hidden; margin-bottom: 16px; }
        .progress-fill { height: 100%; background: #059669; border-radius: inherit; }
        .actions { display: flex; gap: 10px; }
        .filter-tabs { display: flex; gap: 10px; flex-wrap: wrap; margin: 0 0 18px; }
        .filter-tab { display:inline-flex; align-items:center; min-height:38px; padding:8px 13px; border-radius:8px; border:1px solid #d1d5db; color:#374151; text-decoration:none; font-weight:800; font-size:13px; background:#fff; }
        .filter-tab.active { background:#111827; color:#fff; border-color:#111827; }
        .btn-view {
            flex: 1; display: inline-flex; align-items: center; justify-content: center; min-height: 40px;
            background: #111827; color: #ffffff; border-radius: 8px; text-decoration: none; font-weight: 700; font-size: 14px;
        }
        .btn-view:hover { background: black; }
        .locked-card { opacity: .78; }
        .lock-note { display:inline-flex; align-items:center; border-radius:999px; background:#fee2e2; color:#b91c1c; padding:5px 10px; font-size:12px; font-weight:800; }
        .free-note { display:inline-flex; align-items:center; border-radius:999px; background:#dcfce7; color:#166534; padding:5px 10px; font-size:12px; font-weight:800; }
        .btn-locked { flex: 1; display: inline-flex; align-items: center; justify-content: center; min-height: 40px; background: #111827; color: #ffffff; border-radius: 8px; text-decoration: none; font-weight: 700; font-size: 14px; }
        .empty { color: #6b7280; border: 1px dashed #d1d5db; border-radius: 8px; padding: 28px; grid-column: 1 / -1; }
        @media (max-width: 780px) { .page-header { flex-direction: column; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page-header">
    <div>
        <h2>My Course</h2>
        <p>Học theo lộ trình, theo dõi tiến độ từng khóa và tiếp tục bài học gần nhất trong dashboard.</p>
    </div>
    <% if (isStaff) { %>
    <a class="admin-link" href="<%=request.getContextPath()%>/course-admin">Thêm bài vào My Course</a>
    <% } %>
</div>
<% if (request.getAttribute("coursesError") != null) { %>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; border-left:4px solid #ef4444;">
    <%= request.getAttribute("coursesError") %>
</div>
<% } %>

<div class="filter-tabs">
    <a class="filter-tab <%= selectedLanguage.isBlank() ? "active" : "" %>" href="<%=request.getContextPath()%>/courses">Tất cả</a>
    <a class="filter-tab <%= "Japanese".equalsIgnoreCase(selectedLanguage) ? "active" : "" %>" href="<%=request.getContextPath()%>/courses?language=Japanese">Tiếng Nhật</a>
    <a class="filter-tab <%= "Chinese".equalsIgnoreCase(selectedLanguage) ? "active" : "" %>" href="<%=request.getContextPath()%>/courses?language=Chinese">Tiếng Trung</a>
</div>

<div class="course-grid">
    <% if (list != null && !list.isEmpty()) {
        for (Course c : list) {
            boolean freeCourse = isFreeCourse(c);
            boolean locked = !hasPaidAccess && !freeCourse;
            int cid = c.getCourseID();
            int total = totals != null && totals.get(cid) != null ? totals.get(cid) : 0;
            int done = completed != null && completed.get(cid) != null ? completed.get(cid) : 0;
            int pct = total > 0 ? Math.min(100, done * 100 / total) : 0;
    %>
    <article class="course-card <%= locked ? "locked-card" : "" %>">
        <div class="course-meta">
            <span class="language"><%= c.getLanguage() != null ? c.getLanguage() : "Course" %></span>
            <span class="lesson-count"><%= done %>/<%= total %> bài</span>
        </div>
        <% if (locked) { %><div style="margin-bottom:10px;"><span class="lock-note">Cần gói học</span></div><% } else if (freeCourse) { %><div style="margin-bottom:10px;"><span class="free-note">FREE</span></div><% } %>
        <h3 class="course-title"><%= c.getTitle() %></h3>
        <p class="course-desc"><%= c.getDescription() != null ? c.getDescription() : "Khóa học theo lộ trình SinoNihon." %></p>
        <div class="progress-row">
            <span>Tiến độ</span>
            <span><%= pct %>%</span>
        </div>
        <div class="progress-track"><div class="progress-fill" style="width:<%= pct %>%"></div></div>
        <div class="actions">
            <% if (locked) { %>
            <a href="<%=request.getContextPath()%>/service-packages" class="btn-locked">Đăng ký gói để học đầy đủ</a>
            <% } else { %>
            <a href="course-detail?id=<%= cid %>" class="btn-view">Vào học</a>
            <% } %>
        </div>
    </article>
    <%  }
    } else { %>
    <div class="empty">Chưa có khóa học nào. Admin hoặc Mentor có thể thêm khóa học từ mục Thêm bài vào My Course.</div>
    <% } %>
</div>
</body>
</html>
