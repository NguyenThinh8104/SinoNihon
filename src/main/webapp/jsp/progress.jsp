<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User,dao.LessonDAO" %>
<%
  User user = (User) session.getAttribute("user");
  LessonDAO dao = new LessonDAO();
  int courseID = 1;  // demo
  int done = dao.countCompleted(user.getUserId(), courseID);
  int total = dao.totalLesson(courseID);

  int percent = 0;
  if(total != 0){
    percent = done * 100 / total;
  }

  int remain = Math.max(0, total - done);
  String level = "Starter";
  if (percent >= 80) level = "Advanced";
  else if (percent >= 50) level = "Intermediate";
  else if (percent >= 20) level = "Foundation";
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Progress</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    :root {
      --primary: #4338ca;
      --primary-light: #e0e7ff;
      --bg-card: #ffffff;
      --text-main: #1f2937;
      --text-muted: #6b7280;
    }
    body {
      margin: 0;
      padding: 24px;
      font-family: 'Inter', sans-serif;
      background: #ffffff; /* Transparent/White for Iframe */
      color: var(--text-main);
    }
    .page-header { margin-bottom: 30px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px; }
    .page-header h2 { margin: 0 0 5px; font-size: 24px; color: #111827; }
    .page-header p { margin: 0; color: var(--text-muted); font-size: 14px; }

    .grid { display: grid; grid-template-columns: 1fr 1.5fr; gap: 24px; }
    .card { background: var(--bg-card); border: 1px solid #e5e7eb; border-radius: 16px; padding: 24px; box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05); }
    .card h3 { margin: 0 0 20px; font-size: 18px; color: #111827; }

    /* Circular Progress */
    .progress-circle {
      width: 150px; height: 150px;
      border-radius: 50%;
      background: conic-gradient(var(--primary) 0 <%=percent%>%, var(--primary-light) <%=percent%>% 100%);
      display: flex; align-items: center; justify-content: center;
      position: relative; margin: 0 auto 20px;
    }
    .progress-circle::before {
      content: ""; width: 120px; height: 120px;
      border-radius: 50%; background: #fff; position: absolute;
    }
    .circle-value { position: relative; z-index: 2; text-align: center; }
    .circle-value .num { display: block; font-size: 32px; font-weight: 700; color: var(--primary); line-height: 1; }
    .circle-value .txt { font-size: 12px; color: var(--text-muted); margin-top: 5px; }

    /* Stats */
    .stats-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-top: 15px; }
    .stat-box { background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 10px; padding: 12px; text-align: center; }
    .stat-box .label { color: var(--text-muted); font-size: 12px; margin-bottom: 4px; }
    .stat-box .value { font-size: 20px; font-weight: 700; color: #111827; }

    .level-badge { display: inline-block; margin-top: 20px; background: var(--primary-light); color: var(--primary); padding: 6px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; width: 100%; text-align: center; box-sizing: border-box;}

    /* Linear Bar */
    .bar-wrap { background: var(--primary-light); border-radius: 999px; height: 12px; overflow: hidden; margin: 10px 0; }
    .bar { height: 100%; width: <%=percent%>%; background: var(--primary); border-radius: 999px; transition: width 0.5s ease; }
    .milestone { display: flex; justify-content: space-between; font-size: 13px; color: #4b5563; margin-bottom: 5px; }
    .tips { margin: 0; padding-left: 20px; color: #4b5563; line-height: 1.7; font-size: 14px; }

    @media (max-width: 768px) { .grid { grid-template-columns: 1fr; } }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page-header">
  <h2>Tiến độ học tập</h2>
  <p>Theo dõi hành trình và duy trì thói quen học tập mỗi ngày.</p>
</div>

<div class="grid">
  <div class="card">
    <h3>Tổng quan</h3>
    <div class="progress-circle">
      <div class="circle-value">
        <span class="num"><%=percent%>%</span>
        <span class="txt">Hoàn thành</span>
      </div>
    </div>
    <div class="stats-grid">
      <div class="stat-box"><div class="label">Đã học</div><div class="value"><%=done%></div></div>
      <div class="stat-box"><div class="label">Tổng bài</div><div class="value"><%=total%></div></div>
      <div class="stat-box"><div class="label">Còn lại</div><div class="value"><%=remain%></div></div>
    </div>
    <div class="level-badge">Xếp loại hiện tại: <%=level%></div>
  </div>

  <div class="card">
    <h3>Mục tiêu khóa học</h3>
    <div class="bar-wrap"><div class="bar"></div></div>
    <div class="milestone">
      <span><%=done%> / <%=total%> bài học</span>
      <span style="font-weight: 600; color: var(--primary);"><%=percent%>%</span>
    </div>

    <h3 style="margin-top: 30px;">💡 Lời khuyên cho bạn</h3>
    <ul class="tips">
      <li>Dành ra 20-30 phút mỗi ngày vào một khung giờ cố định để học.</li>
      <li>Ôn tập lại từ vựng cũ trước khi bắt đầu bài mới.</li>
      <li>Luyện nói to (Shadowing) theo các file Audio/Video có sẵn.</li>
      <li>Chỉ còn <strong><%= Math.min(5, Math.max(1, remain)) %></strong> bài nữa là bạn sẽ củng cố vững chắc nền tảng hiện tại!</li>
    </ul>
  </div>
</div>
</body>
</html>
