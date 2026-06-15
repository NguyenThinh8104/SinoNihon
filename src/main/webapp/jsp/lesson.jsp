<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, model.Vocabulary" %>
<%
    List<Vocabulary> list = (List<Vocabulary>) request.getAttribute("vocabList");
    String courseTitle = (String) request.getAttribute("courseTitle");
    String lessonTitle = (String) request.getAttribute("lessonTitle");
    Boolean completed = (Boolean) request.getAttribute("lessonCompleted");
    Object lessonID = request.getAttribute("lessonID");
    Object courseID = request.getAttribute("courseID");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Bài học | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #111827; }
        .lesson-shell { display: grid; grid-template-columns: minmax(0, 1fr) 300px; gap: 18px; align-items: start; }
        .header {
            border: 1px solid #e5e7eb; border-radius: 8px; padding: 22px; margin-bottom: 18px;
            background: #fff; box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
        }
        .breadcrumb { color: #6b7280; font-size: 13px; font-weight: 700; margin-bottom: 8px; }
        h2 { margin: 0 0 8px; font-size: 26px; }
        .intro { color: #4b5563; line-height: 1.6; margin: 0; }
        .vocab-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 14px; }
        .vocab-card {
            background: #ffffff; border: 1px solid #e5e7eb; padding: 18px; border-radius: 8px;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04); transition: border-color 0.2s, transform 0.2s, box-shadow 0.2s;
        }
        .vocab-card:hover { border-color: #c7d2fe; transform: translateY(-1px); box-shadow: 0 8px 18px rgba(67, 56, 202, 0.10); }
        .word { font-size: 24px; font-weight: 800; margin-bottom: 8px; }
        .pronounce { color: #1d4ed8; background: #eff6ff; display: inline-block; padding: 4px 8px; border-radius: 8px; font-size: 13px; font-weight: 800; margin-bottom: 12px; }
        .meaning { color: #4b5563; line-height: 1.55; font-size: 14px; }
        .side-panel {
            position: sticky; top: 18px; border: 1px solid #e5e7eb; border-radius: 8px; padding: 18px;
            background: #f9fafb; box-shadow: 0 4px 12px rgba(15, 23, 42, 0.05);
        }
        .side-panel h3 { margin: 0 0 8px; font-size: 18px; }
        .side-panel p { color: #6b7280; line-height: 1.6; font-size: 14px; margin: 0 0 16px; }
        .status {
            display: inline-flex; align-items: center; border-radius: 999px; padding: 6px 10px;
            background: <%= Boolean.TRUE.equals(completed) ? "#ecfdf5" : "#eff6ff" %>;
            color: <%= Boolean.TRUE.equals(completed) ? "#047857" : "#1d4ed8" %>;
            font-size: 12px; font-weight: 800; margin-bottom: 14px;
        }
        .btn {
            width: 100%; border: none; border-radius: 8px; padding: 12px 14px; background: #059669; color: #fff;
            font-family: inherit; font-weight: 800; cursor: pointer; font-size: 14px;
        }
        .btn:hover { background: #047857; }
        .btn.secondary { display: inline-flex; justify-content: center; text-decoration: none; box-sizing: border-box; margin-top: 10px; background: #111827; }
        .btn.secondary:hover { background: #1d4ed8; }
        .empty { color: #6b7280; border: 1px dashed #d1d5db; border-radius: 8px; padding: 28px; }
        @media (max-width: 900px) { .lesson-shell { grid-template-columns: 1fr; } .side-panel { position: static; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<section class="header">
    <div class="breadcrumb"><%= courseTitle != null ? courseTitle : "My Course" %></div>
    <h2><%= lessonTitle != null ? lessonTitle : "Bài học" %></h2>
    <p class="intro">Học từ vựng trọng tâm, ghi nhớ phát âm và đánh dấu hoàn thành để hệ thống cập nhật tiến độ lộ trình.</p>
</section>

<div class="lesson-shell">
    <main>
        <% if (list != null && !list.isEmpty()) { %>
        <div class="vocab-grid">
            <% for (Vocabulary v : list) { %>
            <article class="vocab-card">
                <div class="word"><%= v.getWord() %></div>
                <% if (v.getPronunciation() != null && !v.getPronunciation().isBlank()) { %>
                <div class="pronounce"><%= v.getPronunciation() %></div>
                <% } %>
                <div class="meaning"><%= v.getMeaning() %></div>
            </article>
            <% } %>
        </div>
        <% } else { %>
        <div class="empty">Bài học này chưa có từ vựng. Bạn vẫn có thể đánh dấu hoàn thành nếu đây là bài định hướng hoặc bài thực hành.</div>
        <% } %>
    </main>

    <aside class="side-panel">
        <span class="status"><%= Boolean.TRUE.equals(completed) ? "Đã hoàn thành" : "Đang học" %></span>
        <h3>Hoàn tất bài học</h3>
        <p>Sau khi đã nắm nội dung, đánh dấu hoàn thành để quay về lộ trình và cập nhật tiến độ khóa học.</p>
        <form method="post" action="lesson">
            <input type="hidden" name="lessonID" value="<%= lessonID %>">
            <input type="hidden" name="courseID" value="<%= courseID %>">
            <button type="submit" class="btn"><%= Boolean.TRUE.equals(completed) ? "Lưu lại trạng thái" : "Hoàn thành bài học" %></button>
        </form>
        <a class="btn secondary" href="course-detail?id=<%= courseID %>">Quay lại lộ trình</a>
    </aside>
</div>
</body>
</html>
