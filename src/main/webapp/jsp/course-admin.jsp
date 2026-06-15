<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.Course" %>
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
    List<Course> courses = (List<Course>) request.getAttribute("courses");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản trị My Course</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { margin: 0; padding: 24px; font-family: 'Inter', sans-serif; background: #ffffff; color: #111827; }
        .page-header { display: flex; justify-content: space-between; align-items: flex-start; gap: 18px; margin-bottom: 22px; }
        .page-header h2 { margin: 0 0 6px; font-size: 26px; }
        .page-header p { margin: 0; color: #6b7280; line-height: 1.6; }
        .alert { padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 18px; font-weight: 600; }
        .alert-error { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .alert-success { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 18px; }
        .card { border: 1px solid #e5e7eb; border-radius: 8px; background: #fff; padding: 22px; box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06); }
        .card h3 { margin: 0 0 14px; font-size: 18px; }
        .form-group { margin-bottom: 14px; }
        label { display: block; font-size: 13px; font-weight: 700; color: #374151; margin-bottom: 7px; }
        input, select, textarea {
            width: 100%; box-sizing: border-box; border: 1px solid #d1d5db; border-radius: 8px;
            padding: 11px 12px; font-family: inherit; font-size: 14px; color: #111827; background: #fff;
        }
        textarea { min-height: 118px; resize: vertical; line-height: 1.55; }
        input:focus, select:focus, textarea:focus { outline: none; border-color: #4338ca; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }
        .hint { margin: 7px 0 0; color: #6b7280; font-size: 12px; line-height: 1.55; }
        .btn {
            width: 100%; border: none; border-radius: 8px; background: #111827; color: #fff;
            padding: 12px 14px; font-weight: 700; font-size: 14px; cursor: pointer; font-family: inherit;
        }
        .btn:hover { background: #1d4ed8; }
        .course-list { display: grid; gap: 10px; margin-top: 12px; }
        .course-item { border: 1px solid #e5e7eb; border-radius: 8px; padding: 12px; background: #f9fafb; }
        .course-item strong { display: block; margin-bottom: 4px; }
        .course-item span { color: #6b7280; font-size: 13px; }
        .check-row { display: flex; align-items: flex-start; gap: 10px; padding: 12px; border: 1px solid #e5e7eb; border-radius: 8px; background: #f9fafb; }
        .check-row input { width: auto; margin-top: 3px; }
        .check-row strong { display: block; font-size: 14px; margin-bottom: 3px; }
        .badge-free { display:inline-block; margin-left:6px; padding:2px 7px; border-radius:999px; background:#dcfce7; color:#166534; font-size:11px; font-weight:800; }
        @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } .page-header { flex-direction: column; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page-header">
    <div>
        <h2>Quản trị My Course</h2>
        <p>Thêm khóa học, bài học và từ vựng để học viên tiếp tục học theo lộ trình trong My Course.</p>
    </div>
</div>

<% if (error != null) { %><div class="alert alert-error"><%= error %></div><% } %>
<% if (success != null) { %><div class="alert alert-success"><%= success %></div><% } %>

<div class="grid">
    <section class="card">
        <h3>Thêm khóa học mới</h3>
        <form method="post" action="<%=request.getContextPath()%>/course-admin">
            <input type="hidden" name="action" value="createCourse">
            <div class="form-group">
                <label for="title">Tên khóa học</label>
                <input id="title" name="title" placeholder="Ví dụ: Tiếng Nhật giao tiếp N4" required>
            </div>
            <div class="form-group">
                <label for="language">Ngôn ngữ</label>
                <select id="language" name="language" required>
                    <option value="">Chọn ngôn ngữ</option>
                    <option value="Japanese">Tiếng Nhật</option>
                    <option value="Chinese">Tiếng Trung</option>
                </select>
            </div>
            <div class="form-group">
                <label>Quyền học thử</label>
                <label class="check-row">
                    <input type="checkbox" name="freeAccess">
                    <span>
                        <strong>Cho người dùng free học khóa này</strong>
                        <span class="hint" style="display:block; margin:0;">Nếu bỏ chọn, học viên phải đăng ký gói mới vào học đầy đủ.</span>
                    </span>
                </label>
            </div>
            <div class="form-group">
                <label for="description">Mô tả</label>
                <textarea id="description" name="description" placeholder="Mục tiêu, đối tượng học và kết quả sau khóa..." required></textarea>
            </div>
            <button class="btn" type="submit">Thêm khóa học</button>
        </form>

        <div class="course-list">
            <% if (courses != null) {
                for (Course c : courses) { %>
                <div class="course-item">
                    <strong><%= c.getTitle() %></strong>
                    <span><%= c.getLanguage() %> · ID <%= c.getCourseID() %><% if (isFreeCourse(c)) { %><span class="badge-free">FREE</span><% } %></span>
                </div>
            <%  }
            } %>
        </div>
    </section>

    <section class="card">
        <h3>Thêm bài vào khóa học</h3>
        <form method="post" action="<%=request.getContextPath()%>/course-admin">
            <input type="hidden" name="action" value="addLesson">
            <div class="form-group">
                <label for="courseID">Khóa học</label>
                <select id="courseID" name="courseID" required>
                    <option value="">Chọn khóa học</option>
                    <% if (courses != null) {
                        for (Course c : courses) { %>
                        <option value="<%= c.getCourseID() %>"><%= c.getTitle() %> (<%= c.getLanguage() %>)</option>
                    <%  }
                    } %>
                </select>
            </div>
            <div class="form-group">
                <label for="lessonTitle">Tên bài học</label>
                <input id="lessonTitle" name="lessonTitle" placeholder="Ví dụ: Chào hỏi trong môi trường công việc" required>
            </div>
            <div class="form-group">
                <label for="vocabularyText">Từ vựng trong bài</label>
                <textarea id="vocabularyText" name="vocabularyText" placeholder="挨拶 | aisatsu | Chào hỏi&#10;会議 | kaigi | Cuộc họp&#10;報告 | houkoku | Báo cáo"></textarea>
                <p class="hint">Mỗi dòng một từ vựng theo mẫu: <strong>Từ | phát âm | nghĩa</strong>. Có thể bỏ trống nếu bài chưa cần từ vựng.</p>
            </div>
            <button class="btn" type="submit">Thêm bài học</button>
        </form>
    </section>

    <section class="card">
        <h3>AI sinh bài học</h3>
        <form method="post" action="<%=request.getContextPath()%>/course-admin">
            <input type="hidden" name="action" value="generateLessonAI">
            <div class="form-group">
                <label for="aiCourseID">Khóa học</label>
                <select id="aiCourseID" name="aiCourseID" required>
                    <option value="">Chọn khóa học</option>
                    <% if (courses != null) {
                        for (Course c : courses) { %>
                        <option value="<%= c.getCourseID() %>"><%= c.getTitle() %> (<%= c.getLanguage() %>)</option>
                    <%  }
                    } %>
                </select>
            </div>
            <div class="form-group">
                <label for="aiTopic">Chủ đề bài học</label>
                <input id="aiTopic" name="aiTopic" placeholder="VD: phỏng vấn, chào hỏi công việc, mua sắm..." required>
            </div>
            <div class="form-group">
                <label for="aiLevel">Cấp độ</label>
                <input id="aiLevel" name="aiLevel" placeholder="VD: N5, N4, HSK 1, HSK 2">
            </div>
            <div class="form-group">
                <label for="aiVocabCount">Số từ vựng</label>
                <input id="aiVocabCount" name="aiVocabCount" type="number" min="3" max="30" value="10">
            </div>
            <p class="hint">AI sẽ tạo một bài học mới kèm danh sách từ vựng và thêm thẳng vào khóa đã chọn.</p>
            <button class="btn" type="submit">AI sinh và thêm bài học</button>
        </form>
    </section>
</div>
</body>
</html>
