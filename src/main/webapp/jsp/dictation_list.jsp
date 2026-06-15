<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, model.DictationVideo" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Dictation Library</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }

    .page-header { margin-bottom: 30px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px; }
    .page-header h2 { margin: 0; font-size: 24px; color: #111827; }
    .page-header p { margin: 5px 0 0; color: #6b7280; font-size: 14px; }

    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 24px; }

    .video-card {
      background: #ffffff; border-radius: 16px; padding: 20px; border: 1px solid #e5e7eb;
      box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); transition: all 0.3s ease;
      display: flex; flex-direction: column;
    }
    .video-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px -5px rgba(67, 56, 202, 0.15); border-color: #c7d2fe; }

    .thumbnail-wrap { width: 100%; position: relative; padding-top: 56.25%; /* 16:9 Aspect Ratio */ margin-bottom: 15px; border-radius: 10px; overflow: hidden; background: #f3f4f6;}
    .thumbnail-wrap img { position: absolute; top: 0; left: 0; width: 100%; height: 100%; object-fit: cover; }

    .lang-tag { display: inline-block; padding: 4px 12px; background: #e0e7ff; color: #4338ca; border-radius: 20px; font-size: 12px; font-weight: 600; margin-bottom: 10px; text-transform: uppercase; letter-spacing: 0.5px;}
    .video-card h3 { margin: 0 0 20px; font-size: 16px; color: #111827; line-height: 1.5; flex-grow: 1; font-weight: 600;}

    .btn-practice {
      display: block; text-align: center; text-decoration: none; background: #4338ca; color: white;
      padding: 12px; border-radius: 8px; font-weight: 600; font-size: 14px; transition: background 0.2s;
    }
    .btn-practice:hover { background: #3730a3; }
    .locked-card { opacity: .78; }
    .lock-badge { display:inline-block; padding:4px 10px; border-radius:999px; background:#fee2e2; color:#b91c1c; font-size:12px; font-weight:700; margin-bottom:10px; }
    .btn-locked { display:block; text-align:center; text-decoration:none; background:#111827; color:white; padding:12px; border-radius:8px; font-weight:700; font-size:14px; }
    .card-actions { display:grid; grid-template-columns: 1fr auto; gap:10px; align-items:center; }
    .delete-btn { border:1px solid #fecaca; background:#fff4f1; color:#b42318; border-radius:8px; padding:11px 13px; font-weight:800; cursor:pointer; }
    .danger-btn { display:inline-block; background:#fff4f1; color:#b42318; border:1px solid #fecaca; padding:12px 20px; border-radius:8px; text-decoration:none; font-weight:800; }

    .empty-state { grid-column: 1 / -1; text-align: center; color: #6b7280; padding: 40px; background: #f9fafb; border-radius: 12px; border: 1px dashed #d1d5db; }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="page-header" style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:16px;">
  <div>
    <h2>🎧 Nghe Chép Chính Tả (Dictation)</h2>
    <p>Rèn luyện kỹ năng nghe qua các trích đoạn thực tế.</p>
  </div>
  <%
    Boolean canManage = (Boolean) request.getAttribute("canManage");
    if (Boolean.TRUE.equals(canManage)) {
  %>
  <div style="display:flex; gap:10px; flex-wrap:wrap;">
    <a href="dictation?action=add" style="display:inline-block; background:#4338ca; color:#fff; padding:12px 20px; border-radius:8px; text-decoration:none; font-weight:600; font-size:14px;">
      + Thêm bài mới
    </a>
    <form method="post" action="<%=request.getContextPath()%>/dictation" onsubmit="return confirm('Xóa toàn bộ Dictation?');">
      <input type="hidden" name="action" value="deleteAll">
      <button type="submit" class="danger-btn">Xóa hết</button>
    </form>
  </div>
  <% } %>
</div>

<%
  String success = (String) session.getAttribute("dictationSuccess");
  if (success != null) {
    session.removeAttribute("dictationSuccess");
%>
<div style="background:#ecfdf5; color:#065f46; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #10b981;">
  <%= success %>
</div>
<% } %>
<%
  String error = (String) session.getAttribute("dictationError");
  if (error != null) {
    session.removeAttribute("dictationError");
%>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #ef4444;">
  <%= error %>
</div>
<% } %>
<% if (request.getAttribute("dictationError") != null) { %>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:20px; border-left:4px solid #ef4444;">
  <%= request.getAttribute("dictationError") %>
</div>
<% } %>

<div class="grid">
  <%
    List<DictationVideo> videos = (List<DictationVideo>) request.getAttribute("videos");
    boolean hasPaidAccess = Boolean.TRUE.equals(request.getAttribute("hasPaidAccess"));
    if (videos != null && !videos.isEmpty()) {
      int index = 0;
      for (DictationVideo v : videos) {
        boolean locked = !hasPaidAccess && index >= 1;
  %>
  <div class="video-card <%= locked ? "locked-card" : "" %>">
    <div class="thumbnail-wrap">
      <img src="https://img.youtube.com/vi/<%=v.getYoutubeId()%>/mqdefault.jpg" alt="Thumbnail">
    </div>
    <div><span class="lang-tag"><%=v.getLanguage()%></span></div>
    <% if (locked) { %><div><span class="lock-badge">Cần gói học</span></div><% } %>
    <h3><%=v.getTitle()%></h3>
    <div class="card-actions">
      <% if (locked) { %>
      <a href="<%=request.getContextPath()%>/service-packages" class="btn-locked">Đăng ký gói để mở khóa</a>
      <% } else { %>
      <a href="dictation?action=practice&id=<%=v.getVideoId()%>" class="btn-practice">Bắt đầu luyện tập</a>
      <% } %>
      <% if (Boolean.TRUE.equals(canManage)) { %>
      <form method="post" action="<%=request.getContextPath()%>/dictation" onsubmit="return confirm('Xóa bài dictation này?');">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="id" value="<%=v.getVideoId()%>">
        <button type="submit" class="delete-btn">Xóa</button>
      </form>
      <% } %>
    </div>
  </div>
  <%      index++;
      }
  } else { %>
  <div class="empty-state">
    Chưa có video luyện nghe nào trong thư viện.
  </div>
  <% } %>
</div>

</body>
</html>
