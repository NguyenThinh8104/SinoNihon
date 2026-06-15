<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User" %>
<% User u = (User) request.getAttribute("user"); %>
<%
    String avatar = (u != null && u.getAvatar() != null && !u.getAvatar().trim().isEmpty())
            ? u.getAvatar()
            : "pic/sinonihon-logo.png";
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Profile | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { margin: 0; font-family: 'Inter', sans-serif; background: #ffffff; color: #1f2937; padding: 24px; }
        .container { max-width: 500px; margin: 20px auto; background: #ffffff; padding: 35px; border-radius: 16px; border: 1px solid #e5e7eb; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        h2 { text-align: center; margin-top: 0; margin-bottom: 25px; color: #111827; font-size: 24px;}
        label { display: block; margin-top: 15px; margin-bottom: 5px; font-weight: 500; font-size: 14px; color: #374151;}
        input { width: 100%; padding: 12px 16px; border-radius: 8px; border: 1px solid #d1d5db; font-size: 15px; font-family: inherit; box-sizing: border-box; outline: none; transition: 0.2s;}
        input:focus { border-color: #4338ca; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }
        input:disabled { background: #f3f4f6; color: #6b7280; cursor: not-allowed; }
        .btn-group { display: flex; gap: 15px; margin-top: 25px; }
        button { flex: 1; padding: 12px; border: none; border-radius: 8px; font-size: 15px; font-weight: 600; cursor: pointer; transition: 0.2s; }
        .btn-primary { background: #4338ca; color: white; }
        .btn-primary:hover { background: #3730a3; }
        .btn-secondary { background: #f3f4f6; color: #111827; border: 1px solid #d1d5db; }
        .btn-secondary:hover { background: #e5e7eb; }
        .success { text-align: center; color: #059669; background: #d1fae5; padding: 10px; border-radius: 8px; margin-top: 20px; font-size: 14px; font-weight: 500;}
        .avatar-box { display: flex; align-items: center; gap: 16px; margin-bottom: 18px; padding: 14px; border: 1px solid #e5e7eb; border-radius: 12px; background: #f9fafb; }
        .avatar-box img { width: 82px; height: 82px; border-radius: 50%; object-fit: cover; border: 3px solid #fff; box-shadow: 0 4px 12px rgba(15,23,42,.12); }
        .avatar-box p { margin: 4px 0 0; color: #6b7280; font-size: 13px; line-height: 1.4; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="container">
    <h2>Hồ sơ cá nhân</h2>
    <form method="post" enctype="multipart/form-data">
        <div class="avatar-box">
            <img src="<%=request.getContextPath()%>/<%= avatar %>" alt="Avatar">
            <div>
                <label style="margin-top:0;">Ảnh avatar</label>
                <input type="file" name="avatarFile" accept="image/png,image/jpeg,image/webp,image/gif">
                <p>Hỗ trợ JPG, PNG, WEBP, GIF tối đa 5MB.</p>
            </div>
        </div>
        <label>Tên đăng nhập</label>
        <input value="<%= u.getUsername() %>" disabled>
        <label>Họ và tên</label>
        <input name="fullname" value="<%= u.getFullName() %>" required>
        <label>Số điện thoại</label>
        <input name="phone" value="<%= u.getPhone() %>" required>
        <label>Email</label>
        <input type="email" name="email" value="<%= u.getEmail() %>" required>

        <div class="btn-group">
            <button type="submit" class="btn-primary">Lưu thay đổi</button>
            <button type="button" class="btn-secondary" onclick="window.location.href='${pageContext.request.contextPath}/change-password'">Đổi mật khẩu</button>
        </div>
    </form>
    <% if (request.getAttribute("success") != null) { %>
    <div class="success">✅ Cập nhật hồ sơ thành công!</div>
    <% } %>
</div>
</body>
</html>
