<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Change Password | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { margin: 0; font-family: 'Inter', sans-serif; background: #ffffff; height: 100vh; padding: 24px; color: #1f2937; }
        .box { max-width: 420px; margin: 20px auto; background: #fff; padding: 35px; border-radius: 16px; border: 1px solid #e5e7eb; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        h2 { text-align: center; margin-top: 0; margin-bottom: 25px; font-size: 24px; color: #111827; }
        input { width: 100%; padding: 12px 16px; margin-bottom: 15px; border-radius: 8px; border: 1px solid #d1d5db; font-size: 15px; font-family: inherit; box-sizing: border-box; outline: none; transition: 0.2s; }
        input:focus { border-color: #4338ca; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }
        button { width: 100%; margin-top: 10px; padding: 14px; border: none; border-radius: 8px; background: #4338ca; color: white; font-size: 15px; font-weight: 600; cursor: pointer; transition: 0.2s; }
        button:hover { background: #3730a3; }
        .alert { text-align: center; margin-top: 20px; padding: 12px; border-radius: 8px; font-size: 14px; font-weight: 500; }
        .success { color: #059669; background: #d1fae5; }
        .error { color: #dc2626; background: #fef2f2; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="box">
    <h2>Đổi mật khẩu</h2>
    <form method="post">
        <input type="password" name="oldPassword" placeholder="Mật khẩu cũ" required>
        <input type="password" name="newPassword" placeholder="Mật khẩu mới" required>
        <input type="password" name="confirmPassword" placeholder="Xác nhận mật khẩu mới" required>
        <button type="submit">Cập nhật mật khẩu</button>
    </form>
    <% if (request.getAttribute("success") != null) { %>
    <div class="alert success">✅ Đổi mật khẩu thành công!</div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert error">⚠ <%= request.getAttribute("error") %></div>
    <% } %>
</div>
</body>
</html>
