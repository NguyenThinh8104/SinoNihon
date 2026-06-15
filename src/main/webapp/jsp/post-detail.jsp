<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.Post" %>
<%
    Post p = (Post) request.getAttribute("post");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title><%= p != null ? p.getTitle() : "Bài viết" %></title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,500;1,600&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Be Vietnam Pro', 'Inter', sans-serif;
            background: #f7f4ef; /* Đổi background thành màu nền --paper của home.jsp cho đồng bộ */
            color: #1f2937;
            margin: 0;
            padding: 0; /* Bỏ padding tuyệt đối để Header sát viền top */
        }

        /* Bọc phần nội dung bài viết để đẩy nó xuống dưới Header, không bị dính vào Header */
        .main-content {
            padding: 40px 24px;
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
            background: #ffffff;
            padding: 40px;
            border-radius: 16px;
            border: 1px solid #e5e7eb;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .title {
            font-size: 32px;
            font-weight: 700;
            color: #111827;
            margin-bottom: 12px;
            line-height: 1.4;
        }

        .hashtag {
            color: #16817a; /* Đổi nhẹ tông màu sang màu xanh của dự án */
            font-weight: 600;
            font-size: 14px;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid #f3f4f6;
            display: inline-block;
            background: #eef7f6;
            padding: 4px 12px;
            border-radius: 20px;
        }

        .content {
            font-size: 16px;
            line-height: 1.8;
            color: #374151;
            white-space: pre-wrap; /* Hỗ trợ xuống dòng */
        }

        .back-btn {
            display: inline-flex;
            align-items: center;
            margin-top: 40px;
            padding: 10px 20px;
            background: #f3f4f6;
            color: #4b5563;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.2s;
        }

        .back-btn:hover {
            background: #1a1a2e; /* Hover đổi sang màu ink giống home.jsp */
            color: #ffffff;
        }
    </style>
</head>
<body>

<jsp:include page="/jsp/header.jsp"/>

<div class="main-content">
    <div class="container">
        <% if (p != null) { %>
        <div class="title"><%= p.getTitle() %></div>
        <% if (p.getHashtag() != null && !p.getHashtag().isEmpty()) { %>
        <div class="hashtag"><%= p.getHashtag() %></div>
        <% } %>

        <div class="content"><%= p.getContent() %></div>
        <% } else { %>
        <h2 style="font-weight: 700; text-align: center; color: #6b7280;">Rất tiếc, không tìm thấy bài viết này!</h2>
        <% } %>

        <a href="<%=request.getContextPath()%>/home" class="back-btn">← Quay lại Trang chủ</a>
    </div>
</div>

</body>
</html>