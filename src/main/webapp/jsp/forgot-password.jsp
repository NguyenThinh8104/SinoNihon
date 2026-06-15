<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu | SinoNihon</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root { --ink:#1a1a2e; --paper:#f7f4ef; --red:#c0392b; --teal:#16817a; --light:#fff; --muted:#8a8a8a; --border:#e2ddd6; }
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Be Vietnam Pro',sans-serif; display:flex; flex-direction:column; min-height:100vh; background:var(--paper); color:var(--ink); }
        .auth-wrapper { flex:1; display:flex; align-items:center; justify-content:center; padding:40px 20px; position:relative;
            background-image:url('https://images.unsplash.com/photo-1545569341-9eb8b30979d9?q=80&w=1920&auto=format&fit=crop'); background-size:cover; background-position:center; }
        .auth-wrapper::before { content:""; position:absolute; inset:0; background:linear-gradient(to bottom,rgba(26,26,46,.4),rgba(26,26,46,.7)); z-index:1; }
        .auth-card { position:relative; z-index:2; background:rgba(255,255,255,.9); backdrop-filter:blur(12px); width:100%; max-width:440px;
            border-radius:16px; box-shadow:0 20px 40px rgba(0,0,0,.3); padding:40px; border:1px solid rgba(255,255,255,.6); }
        .auth-brand { text-align:center; margin-bottom:28px; }
        .auth-brand h2 { font-family:'Playfair Display',serif; font-size:28px; margin-bottom:8px; }
        .hint { font-size:14px; color:var(--muted); line-height:1.5; }
        .form-group { margin-bottom:22px; }
        .form-label { display:block; font-size:14px; font-weight:600; margin-bottom:8px; }
        .input-context { position:relative; }
        .input-context i { position:absolute; left:16px; top:50%; transform:translateY(-50%); color:var(--muted); }
        .field-control { width:100%; padding:14px 16px 14px 46px; border:1.5px solid var(--border); border-radius:10px; font-size:15px; }
        .field-control:focus { outline:none; border-color:var(--red); box-shadow:0 0 0 4px rgba(192,57,43,.1); }
        .btn-action-submit { width:100%; padding:14px; background:var(--red); color:#fff; border:none; border-radius:10px; font-size:16px; font-weight:600; cursor:pointer; margin-top:8px; }
        .btn-action-submit:hover:not(:disabled) { background:#a93226; }
        .btn-action-submit:disabled { opacity:0.7; cursor:wait; }
        .alert-danger-box { background:#fef2f2; border-left:4px solid var(--red); padding:12px 16px; border-radius:8px; margin-bottom:20px; font-size:14px; color:var(--red); font-weight:600; }
        .auth-switch-link { text-align:center; margin-top:22px; font-size:14px; }
        .auth-switch-link a { color:var(--red); text-decoration:none; font-weight:600; }
    </style>
</head>
<body>
<jsp:include page="/jsp/header.jsp" />
<div class="auth-wrapper">
    <div class="auth-card">
        <div class="auth-brand">
            <h2>Quên mật khẩu</h2>
            <p class="hint">Nhập email đã đăng ký. Hệ thống gửi mã OTP (hiệu lực 15 phút) để đặt lại mật khẩu.</p>
        </div>
        <% if (request.getAttribute("error") != null) { %>
        <div class="alert-danger-box"><%= request.getAttribute("error") %></div>
        <% } %>
        <form id="forgot-form" action="${pageContext.request.contextPath}/auth" method="post">
            <input type="hidden" name="action" value="forgot">
            <div class="form-group">
                <label class="form-label" for="email">Email</label>
                <div class="input-context">
                    <input type="email" id="email" name="email" class="field-control" placeholder="email@example.com" required>
                    <i class="far fa-envelope"></i>
                </div>
            </div>
            <button type="submit" id="btn-send" class="btn-action-submit">Gửi mã OTP</button>
        </form>
        <script>
            document.getElementById('forgot-form').addEventListener('submit', function() {
                var btn = document.getElementById('btn-send');
                btn.disabled = true;
                btn.textContent = 'Đang gửi...';
            });
        </script>
        <div class="auth-switch-link">
            <a href="${pageContext.request.contextPath}/jsp/login.jsp"><i class="fas fa-arrow-left"></i> Quay lại đăng nhập</a>
        </div>
    </div>
</div>
</body>
</html>
