<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@page import="java.util.*,model.User"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Danh sách Mentor</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background: #ffffff;
            margin: 0;
            padding: 24px;
            color: #1f2937;
        }
        .page-header { margin-bottom: 30px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px; }
        .page-header h2 { margin: 0 0 5px; font-size: 24px; color: #111827; }
        .page-header p { margin: 0; color: #6b7280; font-size: 14px; }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 24px;
        }

        .mentor-card {
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 30px 20px;
            text-align: center;
            transition: all 0.3s ease;
            cursor: pointer;
            text-decoration: none;
            display: block;
            color: inherit;
        }

        .mentor-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px -5px rgba(67, 56, 202, 0.15);
            border-color: #c7d2fe;
        }

        .avatar-wrap {
            width: 90px;
            height: 90px;
            margin: 0 auto 15px;
            border-radius: 50%;
            padding: 3px;
            background: linear-gradient(135deg, #4338ca, #818cf8);
        }

        .mentor-card img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
            border: 3px solid #fff;
            box-sizing: border-box;
        }

        .name { font-weight: 700; font-size: 17px; margin-bottom: 5px; color: #111827; }
        .role { color: #4338ca; font-size: 13px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; background: #e0e7ff; padding: 4px 10px; border-radius: 20px; display: inline-block;}
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="page-header">
    <h2>👨‍🏫 Đội ngũ Mentor</h2>
    <p>Kết nối với những chuyên gia giàu kinh nghiệm để định hướng con đường của bạn.</p>
</div>

<div class="grid">
    <%
        List<User> list = (List<User>) request.getAttribute("list");
        if (list != null) {
            for(User u : list){
                String avatar = (u.getAvatar() != null && !u.getAvatar().trim().isEmpty())
                        ? u.getAvatar()
                        : "pic/sinonihon-logo.png";
    %>
    <a href="mentor?id=<%=u.getUserId()%>" class="mentor-card">
        <div class="avatar-wrap">
            <img src="<%=request.getContextPath()%>/<%=avatar%>" alt="Avatar">
        </div>
        <div class="name"><%=u.getFullName()%></div>
        <div class="role">Chuyên gia</div>
    </a>
    <%
            }
        }
    %>
</div>

</body>
</html>
