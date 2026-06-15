<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.ListeningAudio, java.time.format.DateTimeFormatter" %>
<%
    List<ListeningAudio> audios = (List<ListeningAudio>) request.getAttribute("audios");
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    Boolean canManage = (Boolean) request.getAttribute("canManage");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Test khả năng nghe</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; margin: 0; padding: 24px; background: #ffffff; color: #1f2937; }
        * { box-sizing: border-box; }

        .hero {
            display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap;
            background: linear-gradient(135deg, #4338ca, #6366f1); color: #fff;
            border-radius: 16px; padding: 25px 30px; margin-bottom: 30px;
            box-shadow: 0 10px 25px -5px rgba(67, 56, 202, 0.3);
        }
        .hero h2 { margin: 0 0 8px; font-size: 24px; color: #fff;}
        .hero p { margin: 0; opacity: 0.9; font-size: 15px; }

        .btn-upload {
            text-decoration: none; background: #ffffff; color: #4338ca;
            border-radius: 10px; padding: 12px 20px; font-weight: 600; font-size: 14px;
            transition: all 0.2s; box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .btn-upload:hover { transform: translateY(-2px); box-shadow: 0 6px 12px rgba(0,0,0,0.15); }

        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 20px; }

        .card {
            background: #ffffff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 24px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); transition: all 0.3s;
            display: flex; flex-direction: column;
        }
        .card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px -5px rgba(67, 56, 202, 0.15); border-color: #c7d2fe; }

        .tag {
            display: inline-block; background: #e0e7ff; color: #4338ca; border-radius: 20px;
            padding: 4px 12px; font-size: 12px; font-weight: 600; margin-bottom: 12px;
        }

        .card h3 { margin: 0 0 10px; font-size: 18px; color: #111827; line-height: 1.4; }

        .meta { color: #6b7280; font-size: 13px; margin-bottom: 20px; line-height: 1.6; flex-grow: 1; }
        .meta strong { color: #374151; }

        .action-btn {
            display: block; text-align: center; text-decoration: none; background: #f3f4f6; color: #4338ca;
            border-radius: 10px; padding: 12px; font-size: 14px; font-weight: 600; transition: all 0.2s;
        }
        .action-btn:hover { background: #4338ca; color: white; }
        .locked-card { opacity: .78; }
        .lock-badge { display:inline-block; background:#fee2e2; color:#b91c1c; border-radius:20px; padding:4px 10px; font-size:12px; font-weight:700; margin-bottom:12px; }
        .locked-btn { display:block; text-align:center; text-decoration:none; background:#111827; color:#fff; border-radius:10px; padding:12px; font-size:14px; font-weight:700; }
        .card-actions { display:grid; grid-template-columns: 1fr auto; gap:10px; align-items:center; }
        .delete-btn { border:1px solid #fecaca; background:#fff4f1; color:#b42318; border-radius:10px; padding:11px 13px; font-weight:800; cursor:pointer; }
        .danger-btn { border:1px solid #fecaca; background:#fff4f1; color:#b42318; border-radius:10px; padding:12px 18px; font-weight:800; cursor:pointer; }

        .empty { background: #f9fafb; border: 1px dashed #d1d5db; border-radius: 16px; padding: 40px; text-align: center; color: #6b7280; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="hero">
    <div>
        <h2>🎧 Test khả năng nghe</h2>
        <p>Tải lên file âm thanh, luyện nghe và chép lại nội dung bạn nghe được.</p>
    </div>
    <% if (Boolean.TRUE.equals(canManage)) { %>
    <div style="display:flex; gap:10px; flex-wrap:wrap;">
        <a class="btn-upload" href="<%=request.getContextPath()%>/listening-test?action=upload">+ Tải file nghe lên</a>
        <form method="post" action="<%=request.getContextPath()%>/listening-test" onsubmit="return confirm('Xóa toàn bộ Listening Test?');">
            <input type="hidden" name="action" value="deleteAll">
            <button type="submit" class="danger-btn">Xóa hết</button>
        </form>
    </div>
    <% } %>
</div>
<%
    String listeningSuccess = (String) session.getAttribute("listeningSuccess");
    if (listeningSuccess != null) {
        session.removeAttribute("listeningSuccess");
%>
<div style="background:#ecfdf5; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #10b981;">
    <%= listeningSuccess %>
</div>
<% } %>
<%
    String listeningSessionError = (String) session.getAttribute("listeningError");
    if (listeningSessionError != null) {
        session.removeAttribute("listeningError");
%>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #ef4444;">
    <%= listeningSessionError %>
</div>
<% } %>
<% if (request.getAttribute("listeningError") != null) { %>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #ef4444;">
    <%= request.getAttribute("listeningError") %>
</div>
<% } %>

<% if (audios == null || audios.isEmpty()) { %>
<div class="empty">
    <div style="font-size: 40px; margin-bottom: 15px;">📂</div>
    <h3>Chưa có file nghe nào</h3>
    <p>Hãy tải lên file âm thanh đầu tiên để bắt đầu luyện tập cùng mọi người.</p>
</div>
<% } else { %>
<div class="grid">
    <%
        boolean hasPaidAccess = Boolean.TRUE.equals(request.getAttribute("hasPaidAccess"));
        for (int i = 0; i < audios.size(); i++) {
            ListeningAudio audio = audios.get(i);
            boolean locked = !hasPaidAccess && i >= 1;
    %>
    <div class="card <%= locked ? "locked-card" : "" %>">
        <div><span class="tag"><%= audio.getLanguage() %></span></div>
        <% if (locked) { %><div><span class="lock-badge">Cần gói học</span></div><% } %>
        <h3><%= audio.getTitle() %></h3>
        <div class="meta">
            Người tải: <strong><%= audio.getUploaderName() %></strong><br>
            Tải lên lúc: <strong><%= audio.getCreatedAt() != null ? audio.getCreatedAt().format(formatter) : "-" %></strong>
        </div>
        <div class="card-actions">
            <% if (locked) { %>
            <a class="locked-btn" href="<%=request.getContextPath()%>/service-packages">Đăng ký gói để mở khóa</a>
            <% } else { %>
            <a class="action-btn" href="<%=request.getContextPath()%>/listening-test?action=practice&id=<%=audio.getAudioId()%>">Bắt đầu test nghe →</a>
            <% } %>
            <% if (Boolean.TRUE.equals(canManage)) { %>
            <form method="post" action="<%=request.getContextPath()%>/listening-test" onsubmit="return confirm('Xóa bài Listening Test này?');">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<%=audio.getAudioId()%>">
                <button type="submit" class="delete-btn">Xóa</button>
            </form>
            <% } %>
        </div>
    </div>
    <% } %>
</div>
<% } %>

</body>
</html>
