<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.Cookie" %>
<%
    String rememberedUser = null;
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie c : cookies) {
            if ("sinonihon_remember_user".equals(c.getName()) && c.getValue() != null && !c.getValue().isBlank()) {
                rememberedUser = c.getValue();
                break;
            }
        }
    }
    String typedUser = (String) request.getAttribute("typedUsername");
    String usernameValue = typedUser != null ? typedUser : (rememberedUser != null ? rememberedUser : "");
    boolean rememberChecked = Boolean.TRUE.equals(request.getAttribute("rememberMe"))
            || (typedUser == null && rememberedUser != null);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | SinoNihon</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,500;1,600&display=swap" rel="stylesheet">

    <style>
        :root {
            --ink:     #1a1a2e;
            --paper:   #f7f4ef;
            --red:     #c0392b;
            --gold:    #e8a020;
            --teal:    #16817a;
            --light:   #ffffff;
            --muted:   #8a8a8a;
            --border:  #e2ddd6;
            --shadow:  0 8px 32px rgba(26,26,46,0.10);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Be Vietnam Pro', sans-serif;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            background-color: var(--paper);
            color: var(--ink);
        }

        .header {
            background: var(--light) !important;
            padding: 16px 48px !important;
            display: flex !important;
            justify-content: space-between !important;
            align-items: center !important;
            border-bottom: 1px solid var(--border) !important;
            position: sticky !important;
            top: 0 !important;
            z-index: 100 !important;
        }

        .header .logo {
            display: flex !important;
            align-items: center !important;
            text-decoration: none !important;
        }

        .header .logo img {
            width: 42px !important;
            height: 42px !important;
            object-fit: cover !important;
            border-radius: 50% !important;
        }

        .header .logo .logo-name {
            font-family: 'Playfair Display', serif !important;
            font-size: 24px !important;
            font-weight: 700 !important;
            color: var(--ink) !important;
            letter-spacing: 0.4px !important;
        }

        .header .logo .logo-accent {
            color: var(--red) !important;
        }

        .header .nav a {
            margin-left: 24px !important;
            text-decoration: none !important;
            color: var(--ink) !important;
            font-weight: 500 !important;
            font-size: 14px !important;
            transition: color 0.2s !important;
            background: transparent !important;
        }

        .header .nav a:hover { color: var(--red) !important; }

        .header .nav a.btn {
            padding: 8px 18px !important;
            border-radius: 6px !important;
            background: var(--ink) !important;
            color: white !important;
            font-size: 13px !important;
        }

        .header .nav a.btn:hover {
            background: var(--red) !important;
            color: white !important;
        }

        .auth-wrapper {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 20px;
            position: relative;
            background-image: url('https://images.unsplash.com/photo-1545569341-9eb8b30979d9?q=80&w=1920&auto=format&fit=crop');
            background-size: cover;
            background-position: center;
        }

        .auth-wrapper::before {
            content: "";
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: linear-gradient(to bottom, rgba(26, 26, 46, 0.4), rgba(26, 26, 46, 0.7));
            z-index: 1;
        }

        .auth-card {
            position: relative;
            z-index: 2;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            width: 100%;
            max-width: 420px;
            border-radius: 16px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
            padding: 45px 40px;
            border: 1px solid rgba(255, 255, 255, 0.6);
            animation: fadeIn 0.6s ease-out;
        }

        .auth-brand {
            text-align: center;
            margin-bottom: 35px;
        }
        .auth-brand h2 {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            font-weight: 700;
            color: var(--ink);
            margin-bottom: 10px;
        }
        .auth-brand p {
            color: var(--muted);
            font-size: 15px;
        }

        .form-group {
            margin-bottom: 24px;
        }
        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--ink);
            margin-bottom: 8px;
        }
        .input-context {
            position: relative;
        }
        .input-context i {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--muted);
            font-size: 16px;
            transition: color 0.3s ease;
        }
        .field-control {
            width: 100%;
            padding: 14px 16px 14px 46px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-size: 15px;
            color: var(--ink);
            background-color: rgba(255, 255, 255, 0.95);
            transition: all 0.3s ease;
            font-family: 'Be Vietnam Pro', sans-serif;
        }

        .field-control:focus {
            outline: none;
            border-color: var(--red);
            background-color: #ffffff;
            box-shadow: 0 0 0 4px rgba(192, 57, 43, 0.1);
        }
        .field-control:focus + i {
            color: var(--red);
        }

        .btn-action-submit {
            width: 100%;
            padding: 14px;
            background: var(--red);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            letter-spacing: 0.5px;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 10px;
            box-shadow: 0 4px 15px rgba(192, 57, 43, 0.2);
        }
        .btn-action-submit:hover {
            box-shadow: 0 6px 20px rgba(192, 57, 43, 0.3);
            transform: translateY(-2px);
            background: #a93226;
        }

        .alert-danger-box {
            background-color: rgba(254, 242, 242, 0.95);
            border-left: 4px solid var(--red);
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .alert-danger-box span {
            color: var(--red);
            font-size: 14px;
            font-weight: 600;
        }

        /* --- THÊM CLASS THÔNG BÁO THÀNH CÔNG --- */
        .alert-success-box {
            background-color: #f0fdf4;
            border-left: 4px solid var(--teal);
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .alert-success-box span {
            color: var(--teal);
            font-size: 14px;
            font-weight: 600;
        }

        .auth-switch-link {
            text-align: center;
            margin-top: 24px;
            font-size: 14px;
            color: var(--muted);
            font-weight: 500;
        }
        .auth-switch-link a {
            color: var(--red);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.2s;
        }
        .auth-switch-link a:hover {
            color: #a93226;
        }

        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin: -8px 0 20px;
            flex-wrap: wrap;
            gap: 10px;
        }
        .remember-me {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            color: var(--ink);
            cursor: pointer;
            user-select: none;
        }
        .remember-me input {
            width: 16px;
            height: 16px;
            accent-color: var(--red);
            cursor: pointer;
        }
        .forgot-link {
            font-size: 14px;
            color: var(--red);
            text-decoration: none;
            font-weight: 600;
        }
        .forgot-link:hover { color: #a93226; }

        @keyframes fadeIn {
            from { opacity: 0; transform: scale(0.95) translateY(10px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }
    </style>
</head>
<body>

<jsp:include page="/jsp/header.jsp" />

<div class="auth-wrapper">
    <div class="auth-card">
        <div class="auth-brand">
            <h2>SinoNihon</h2>
        </div>

        <% if (request.getAttribute("loginError") != null) { %>
        <div class="alert-danger-box">
            <i class="fas fa-circle-exclamation" style="color: #c0392b;"></i>
            <span><%= request.getAttribute("loginError") %></span>
        </div>
        <% } %>

        <% if ("success".equals(request.getParameter("register"))) { %>
        <div class="alert-success-box">
            <i class="fas fa-check-circle" style="color: var(--teal);"></i>
            <span>Register Successfully! Đăng nhập để mở pop-up định hướng miễn phí.</span>
        </div>
        <% } %>

        <% if ("success".equals(request.getParameter("reset"))) { %>
        <div class="alert-success-box">
            <i class="fas fa-check-circle" style="color: var(--teal);"></i>
            <span>Password reset successfully!</span>
        </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/auth" method="POST">
            <input type="hidden" name="action" value="login"/>
            <% if ("1".equals(request.getParameter("newUser"))) { %>
            <input type="hidden" name="newUser" value="1"/>
            <% } %>

            <div class="form-group">
                <label class="form-label" for="username">Username</label>
                <div class="input-context">
                    <input type="text" id="username" name="username" class="field-control"
                           value="<%= usernameValue %>"
                           placeholder="Enter username..." required autocomplete="username" />
                    <i class="far fa-user"></i>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Password</label>
                <div class="input-context">
                    <input type="password" id="password" name="password" class="field-control"
                           placeholder="Enter password..." required autocomplete="current-password" />
                    <i class="fas fa-lock"></i>
                </div>
            </div>

            <div class="form-options">
                <label class="remember-me">
                    <input type="checkbox" name="rememberMe" value="on" <%= rememberChecked ? "checked" : "" %>>
                    Remember me
                </label>
                <a href="${pageContext.request.contextPath}/auth?action=forgot" class="forgot-link">Forgot Password?</a>
            </div>

            <button type="submit" class="btn-action-submit">Log in</button>
        </form>

        <div class="auth-switch-link">
            Don't have an account? <a href="${pageContext.request.contextPath}/jsp/register.jsp">Register</a>
        </div>
    </div>
</div>
<script>
    // Bẻ khóa Iframe (Frame-busting)
    if (window.top !== window.self) {
        window.top.location = window.location.href;
    }
</script>
</body>
</html>
