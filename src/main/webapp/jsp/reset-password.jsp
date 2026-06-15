<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String emailParam = request.getParameter("email");
    if (emailParam == null) emailParam = (String) request.getAttribute("email");
    String devOtp = (String) session.getAttribute("devOtp");
    boolean justSent = "1".equals(request.getParameter("sent"));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đặt lại mật khẩu | SinoNihon</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root { --ink:#1a1a2e; --paper:#f7f4ef; --red:#c0392b; --teal:#16817a; --muted:#8a8a8a; --border:#e2ddd6; }
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Be Vietnam Pro',sans-serif; display:flex; flex-direction:column; min-height:100vh; background:var(--paper); color:var(--ink); }
        .auth-wrapper { flex:1; display:flex; align-items:center; justify-content:center; padding:40px 20px; position:relative;
            background-image:url('https://images.unsplash.com/photo-1545569341-9eb8b30979d9?q=80&w=1920&auto=format&fit=crop'); background-size:cover; }
        .auth-wrapper::before { content:""; position:absolute; inset:0; background:linear-gradient(to bottom,rgba(26,26,46,.4),rgba(26,26,46,.7)); z-index:1; }
        .auth-card { position:relative; z-index:2; background:rgba(255,255,255,.9); backdrop-filter:blur(12px); width:100%; max-width:440px;
            border-radius:16px; box-shadow:0 20px 40px rgba(0,0,0,.3); padding:40px; }
        .auth-brand { text-align:center; margin-bottom:24px; }
        .auth-brand h2 { font-family:'Playfair Display',serif; font-size:28px; margin-bottom:8px; }
        .hint { font-size:14px; color:var(--muted); line-height:1.5; }
        .form-group { margin-bottom:20px; }
        .form-label { display:block; font-size:14px; font-weight:600; margin-bottom:8px; }
        .input-context { position:relative; }
        .input-context i { position:absolute; left:16px; top:50%; transform:translateY(-50%); color:var(--muted); }
        .field-control { width:100%; padding:14px 16px 14px 46px; border:1.5px solid var(--border); border-radius:10px; font-size:15px; }
        .field-control:focus { outline:none; border-color:var(--red); }
        .btn-action-submit { width:100%; padding:14px; background:var(--red); color:#fff; border:none; border-radius:10px; font-size:16px; font-weight:600; cursor:pointer; margin-top:8px; }
        .alert-danger-box { background:#fef2f2; border-left:4px solid var(--red); padding:12px 16px; border-radius:8px; margin-bottom:18px; font-size:14px; color:var(--red); font-weight:600; }
        .alert-info-box { background:#eff6ff; border-left:4px solid #3b82f6; padding:12px 16px; border-radius:8px; margin-bottom:18px; font-size:14px; color:#1e40af; }
        .alert-dev-box { background:#fffbeb; border-left:4px solid #f59e0b; padding:12px 16px; border-radius:8px; margin-bottom:18px; font-size:14px; color:#92400e; }
        .auth-switch-link { text-align:center; margin-top:20px; font-size:14px; }
        .auth-switch-link a { color:var(--red); text-decoration:none; font-weight:600; }
    </style>
</head>
<body>
<jsp:include page="/jsp/header.jsp" />
<div class="auth-wrapper">
    <div class="auth-card">
        <div class="auth-brand">
            <h2>Đặt lại mật khẩu</h2>
            <p class="hint">Nhập mã OTP và mật khẩu mới.</p>
        </div>

        <% if (justSent) { %>
        <div class="alert-info-box">
            Nếu email tồn tại trong hệ thống, mã OTP đang được gửi. Kiểm tra hộp thư trong 1–2 phút (cả thư rác).
        </div>
        <% } %>

        <% if (devOtp != null) { %>
        <div class="alert-dev-box">
            <b>Chế độ dev:</b> Chưa cấu hình email. Mã OTP của bạn: <b><%= devOtp %></b>
        </div>
        <% } %>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert-danger-box"><%= request.getAttribute("error") %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/auth" method="post">
            <input type="hidden" name="action" value="reset">

            <div class="form-group">
                <label class="form-label" for="email">Email</label>
                <div class="input-context">
                    <input type="email" id="email" name="email" class="field-control"
                           value="<%= emailParam != null ? emailParam : "" %>" required>
                    <i class="far fa-envelope"></i>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="otp">Mã OTP (6 số)</label>
                <div class="input-context">
                    <input type="text" id="otp" name="otp" class="field-control"
                           placeholder="123456" pattern="[0-9]{6}" maxlength="6" required>
                    <i class="fas fa-key"></i>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="newPassword">Mật khẩu mới</label>
                <div class="input-context">
                    <input type="password" id="newPassword" name="newPassword" class="field-control"
                           placeholder="Ít nhất 4 ký tự" minlength="4" required>
                    <i class="fas fa-lock"></i>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="confirmPassword">Xác nhận mật khẩu</label>
                <div class="input-context">
                    <input type="password" id="confirmPassword" name="confirmPassword" class="field-control"
                           placeholder="Nhập lại mật khẩu" minlength="4" required>
                    <i class="fas fa-lock"></i>
                </div>
            </div>

            <button type="submit" class="btn-action-submit">Đặt lại mật khẩu</button>
        </form>

        <div class="auth-switch-link">
            <a href="${pageContext.request.contextPath}/auth?action=forgot">Gửi lại mã OTP</a>
            &nbsp;·&nbsp;
            <a href="${pageContext.request.contextPath}/jsp/login.jsp">Đăng nhập</a>
        </div>
    </div>
</div>
</body>
</html>
