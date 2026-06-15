<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@page import="model.User"%>
<%
    User m = (User) request.getAttribute("mentor");
    String avatar = (m != null && m.getAvatar() != null && !m.getAvatar().trim().isEmpty())
            ? m.getAvatar()
            : "pic/sinonihon-logo.png";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Thông tin Mentor</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
        .container { max-width: 800px; margin: auto; }

        .header-card {
            background: linear-gradient(135deg, #4338ca, #6366f1);
            border-radius: 16px 16px 0 0;
            padding: 40px 30px;
            color: white;
            display: flex;
            align-items: center;
            gap: 25px;
        }
        .header-card img {
            width: 130px; height: 130px; border-radius: 50%;
            object-fit: cover; border: 4px solid rgba(255,255,255,0.2);
        }
        .name { font-size: 26px; font-weight: 700; margin-bottom: 10px; }
        .info { color: #e0e7ff; font-size: 14px; margin-bottom: 5px; display: flex; align-items: center; gap: 8px;}

        .body-card {
            background: white;
            border: 1px solid #e5e7eb;
            border-top: none;
            border-radius: 0 0 16px 16px;
            padding: 30px;
            box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.05);
        }

        .section { margin-bottom: 25px; }
        .section h3 {
            font-size: 16px; color: #4338ca; margin: 0 0 12px;
            text-transform: uppercase; letter-spacing: 0.5px;
            border-bottom: 2px solid #e0e7ff; padding-bottom: 8px; display: inline-block;
        }
        .section p { line-height: 1.7; color: #4b5563; font-size: 15px; white-space: pre-line; margin: 0; }

        .btn-back { display: inline-block; margin-bottom: 20px; color: #6b7280; text-decoration: none; font-weight: 500; transition: color 0.2s; }
        .btn-back:hover { color: #4338ca; }
        .booking-box { margin-top: 28px; border-top: 1px solid #e5e7eb; padding-top: 24px; }
        .booking-box label { display:block; margin: 12px 0 6px; color:#374151; font-size:14px; font-weight:700; }
        .booking-box input, .booking-box textarea {
            width:100%; border:1px solid #d1d5db; border-radius:8px; padding:11px 12px;
            font-family:inherit; font-size:14px; box-sizing:border-box;
        }
        .booking-box textarea { min-height:86px; resize:vertical; }
        .btn-book { margin-top:16px; width:100%; border:0; border-radius:8px; padding:13px; background:#4338ca; color:#fff; font-weight:700; cursor:pointer; }
        .success { background:#ecfdf5; color:#065f46; border-left:4px solid #10b981; padding:12px 14px; border-radius:8px; margin-bottom:18px; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="container">
    <a href="mentor" class="btn-back">← Quay lại danh sách</a>

    <div class="header-card">
        <img src="<%=request.getContextPath()%>/<%=avatar%>" alt="Avatar">
        <div>
            <div class="name"><%=m.getFullName()%></div>
            <div class="info"><span>📧</span> <%=m.getEmail()%></div>
            <div class="info"><span>📞</span> <%=m.getPhone()%></div>
        </div>
    </div>

    <div class="body-card">
        <% if (request.getAttribute("bookingSuccess") != null) { %>
        <div class="success"><%= request.getAttribute("bookingSuccess") %></div>
        <% } %>
        <div class="section">
            <h3>🧠 Giới thiệu</h3>
            <p><%=m.getBio()%></p>
        </div>
        <div class="section">
            <h3>💼 Kinh nghiệm</h3>
            <p><%=m.getExperience()%></p>
        </div>
        <div class="section">
            <h3>🎓 Học vấn</h3>
            <p><%=m.getEducation()%></p>
        </div>
        <div class="section">
            <h3>🛠 Kỹ năng</h3>
            <p><%=m.getSkills()%></p>
        </div>
        <div class="section">
            <h3>🌐 Ngôn ngữ</h3>
            <p><%=m.getLanguages()%></p>
        </div>
        <div class="booking-box">
            <h3>Đặt lịch 1 giờ mentor định hướng free</h3>
            <form method="post" action="<%=request.getContextPath()%>/mentor">
                <input type="hidden" name="action" value="book">
                <input type="hidden" name="mentorId" value="<%=m.getUserId()%>">
                <label>Mục tiêu bạn muốn được định hướng</label>
                <input name="goal" placeholder="VD: học N5 để phỏng vấn, chuẩn bị du học, đổi ngành..." required>
                <label>Thời gian mong muốn</label>
                <input name="preferredTime" placeholder="VD: Tối thứ 4, 20:00 ngày 12/06" required>
                <label>Ghi chú thêm</label>
                <textarea name="note" placeholder="Trình độ hiện tại, ngành quan tâm, khó khăn đang gặp..."></textarea>
                <button type="submit" class="btn-book">Gửi lịch hẹn free</button>
            </form>
        </div>
    </div>
</div>

</body>
</html>
