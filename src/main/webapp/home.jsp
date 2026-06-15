<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Post" %>
<%@ page import="model.ServicePackage, model.User, dao.ServicePackageDAO" %>
<%
    List<ServicePackage> servicePackages = (List<ServicePackage>) request.getAttribute("servicePackages");
    if (servicePackages == null) {
        try {
            servicePackages = new ServicePackageDAO().getActivePackages();
        } catch (Exception ignored) {
        }
    }
    User currentUser = (User) session.getAttribute("user");
    String packageHref = currentUser == null
            ? request.getContextPath() + "/jsp/register.jsp"
            : request.getContextPath() + "/dashboard?open=packages";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SinoNihon – Learn Chinese & Japanese</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Noto+Color+Emoji&family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,500;1,600&display=swap"
          rel="stylesheet">

    <style>
        :root {
            --ink: #1a1a2e;
            --paper: #f7f4ef;
            --red: #c0392b;
            --gold: #e8a020;
            --teal: #16817a;
            --light: #ffffff;
            --muted: #8a8a8a;
            --border: #e2ddd6;
            --shadow: 0 8px 32px rgba(26,26,46,0.10);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Be Vietnam Pro', sans-serif;
            background: var(--paper);
            color: var(--ink);
            overflow-x: hidden;
        }

        /* Class ép hệ thống dùng font emoji để hiển thị hình lá cờ */
        .flag-emoji {
            font-family: 'Noto Color Emoji', -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        /* ── HEADER ─────────────────────────────────────── */
        header {
            background: var(--light);
            padding: 16px 48px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .logo {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            font-weight: 700;
            color: var(--ink);
            letter-spacing: 0.3px;
        }

        .logo span {
            color: var(--red);
        }

        nav a {
            margin-left: 24px;
            text-decoration: none;
            color: var(--ink);
            font-weight: 500;
            font-size: 14px;
            transition: color 0.2s;
        }

        nav a:hover {
            color: var(--red);
        }

        nav a.btn-nav {
            padding: 8px 18px;
            border-radius: 6px;
            background: var(--ink);
            color: white;
            font-size: 13px;
        }

        nav a.btn-nav:hover {
            background: var(--red);
            color: white;
        }

        /* ── HERO ────────────────────────────────────────── */
        .hero {
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: center;
            gap: 60px;
            padding: 90px 80px 70px;
            background: linear-gradient(135deg, #fff8f0 0%, var(--paper) 100%);
            position: relative;
            overflow: hidden;
        }

        .hero::before {
            content: '語';
            font-size: 340px;
            font-family: 'Playfair Display', serif;
            font-weight: 600;
            color: rgba(192,57,43,0.04);
            position: absolute;
            right: -30px;
            top: -60px;
            line-height: 1;
            pointer-events: none;
        }

        .hero-text h1 {
            font-family: 'Playfair Display', serif;
            font-weight: 700;
            font-size: 48px;
            line-height: 1.2;
            margin-bottom: 18px;
        }

        .hero-text h1 em {
            font-style: italic;
            color: var(--red);
        }

        .hero-text p {
            font-size: 17px;
            color: #555;
            line-height: 1.7;
            max-width: 420px;
            margin-bottom: 32px;
        }

        .hero-cta {
            display: flex;
            gap: 14px;
            flex-wrap: wrap;
        }

        .btn-primary {
            padding: 13px 26px;
            background: var(--red);
            color: white;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
            transition: background 0.2s, transform 0.15s;
        }

        .btn-primary:hover {
            background: #a93226;
            transform: translateY(-1px);
        }

        .btn-outline {
            padding: 13px 26px;
            border: 2px solid var(--ink);
            color: var(--ink);
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
            transition: all 0.2s;
        }

        .btn-outline:hover {
            background: var(--ink);
            color: white;
        }

        .hero-chars {
            display: flex;
            gap: 18px;
            justify-content: center;
            flex-wrap: wrap;
        }

        .char-card {
            background: white;
            border-radius: 16px;
            padding: 22px 28px;
            text-align: center;
            box-shadow: var(--shadow);
            border: 1px solid var(--border);
            transition: transform 0.25s;
            cursor: pointer; /* Đã thêm con trỏ bàn tay khi hover */
        }

        .char-card:hover {
            transform: translateY(-4px);
        }

        .char-card .kanji {
            font-family: 'Playfair Display', serif;
            font-weight: 600;
            font-size: 52px;
            line-height: 1;
            display: block;
            margin-bottom: 6px;
        }

        .char-card .romanji {
            font-size: 13px;
            color: var(--muted);
        }

        .char-card.cn .kanji {
            color: var(--red);
        }

        .char-card.jp .kanji {
            color: var(--teal);
        }

        /* ── COURSES ─────────────────────────────────────── */
        .section-label {
            text-align: center;
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 2px;
            text-transform: uppercase;
            color: var(--muted);
            margin-bottom: 12px;
        }

        .section-title {
            text-align: center;
            font-family: 'Playfair Display', serif;
            font-weight: 700;
            font-size: 34px;
            margin-bottom: 48px;
        }

        .courses {
            padding: 80px 60px;
            background: white;
        }

        .course-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 28px;
            max-width: 1000px;
            margin: 0 auto;
        }

        .course-box {
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 32px 28px;
            transition: box-shadow 0.25s, transform 0.25s;
            position: relative;
            overflow: hidden;
        }

        .course-box::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            height: 3px;
            background: var(--accent, var(--red));
            transform: scaleX(0);
            transition: transform 0.3s;
            transform-origin: left;
        }

        .course-box:hover {
            box-shadow: var(--shadow);
            transform: translateY(-3px);
        }

        .course-box:hover::after {
            transform: scaleX(1);
        }

        .course-box.cn {
            --accent: var(--red);
        }

        .course-box.jp {
            --accent: var(--teal);
        }

        .course-box.test {
            --accent: var(--gold);
        }

        .course-box .icon {
            font-size: 36px;
            margin-bottom: 14px;
            display: block;
        }

        .course-box h2 {
            font-size: 20px;
            margin-bottom: 8px;
        }

        .course-box p {
            color: #666;
            font-size: 14.5px;
            line-height: 1.6;
            margin-bottom: 20px;
        }

        .course-box a {
            display: inline-block;
            padding: 9px 18px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            background: var(--accent, var(--red));
            color: white;
            transition: opacity 0.2s;
        }

        .course-box a:hover {
            opacity: 0.85;
        }

        /* ── SERVICE PACKAGES ───────────────────────────── */
        .pricing-section {
            padding: 80px 60px;
            background: #fffaf4;
            border-top: 1px solid var(--border);
            border-bottom: 1px solid var(--border);
        }

        .pricing-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            max-width: 1100px;
            margin: 0 auto;
        }

        .pricing-card {
            background: var(--light);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 30px 26px;
            box-shadow: 0 8px 24px rgba(26,26,46,0.08);
            display: flex;
            flex-direction: column;
            min-height: 340px;
            position: relative;
            transition: border-color 0.2s, box-shadow 0.25s, transform 0.25s;
        }

        .pricing-card:hover {
            border-color: var(--red);
            box-shadow: 0 14px 34px rgba(192,57,43,0.16);
            transform: translateY(-6px);
        }

        .pricing-badge {
            width: fit-content;
            padding: 6px 12px;
            border-radius: 999px;
            background: #fbe9e7;
            color: var(--red);
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 16px;
        }

        .pricing-card h3 {
            font-size: 22px;
            margin-bottom: 12px;
        }

        .pricing-desc {
            color: #666;
            font-size: 14.5px;
            line-height: 1.65;
            min-height: 72px;
            margin-bottom: 18px;
        }

        .pricing-price {
            font-size: 34px;
            font-weight: 700;
            color: var(--ink);
            margin-bottom: 4px;
        }

        .pricing-duration {
            color: var(--muted);
            font-size: 14px;
            margin-bottom: 22px;
        }

        .pricing-features {
            list-style: none;
            color: #4b5563;
            font-size: 14px;
            line-height: 1.9;
            margin-bottom: 24px;
            flex: 1;
        }

        .pricing-features li::before {
            content: "✓";
            color: var(--teal);
            font-weight: 700;
            margin-right: 8px;
        }

        .pricing-card a {
            text-align: center;
            padding: 12px 18px;
            border-radius: 8px;
            text-decoration: none;
            background: var(--ink);
            color: white;
            font-weight: 600;
            transition: background 0.2s, box-shadow 0.2s, transform 0.15s;
        }

        .pricing-card:hover a,
        .pricing-card a:hover {
            background: var(--red);
            box-shadow: 0 8px 18px rgba(192,57,43,0.22);
            transform: translateY(-1px);
        }

        /* ── BLOG/POSTS SECTION ──────────────────────────── */
        .posts-section {
            padding: 80px 60px;
            background: var(--paper);
        }

        .posts-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 28px;
            max-width: 1100px;
            margin: 0 auto;
        }

        .post-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 32px 28px;
            display: flex;
            flex-direction: column;
            transition: box-shadow 0.25s, transform 0.25s;
            position: relative;
        }

        .post-card:hover {
            box-shadow: var(--shadow);
            transform: translateY(-4px);
            border-color: var(--teal);
        }

        .post-card h3 {
            font-family: 'Playfair Display', serif;
            font-weight: 700;
            font-size: 22px;
            color: var(--ink);
            margin-bottom: 14px;
            line-height: 1.4;
        }

        .post-card p {
            color: #555;
            font-size: 14.5px;
            line-height: 1.6;
            flex-grow: 1;
            margin-bottom: 10px;
        }

        .post-card .hashtags {
            color: var(--teal);
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .post-card .read-more {
            color: var(--red);
            text-decoration: none;
            font-weight: 600;
            font-size: 14.5px;
            display: inline-flex;
            align-items: center;
            transition: opacity 0.2s;
        }

        .post-card .read-more:hover {
            opacity: 0.7;
        }

        /* ── AI SECTION ──────────────────────────────────── */
        .ai-section {
            padding: 90px 60px;
            background: var(--ink);
            color: white;
            position: relative;
            overflow: hidden;
        }

        .ai-section::before {
            content: 'AI';
            font-family: 'Playfair Display', serif;
            font-size: 260px;
            color: rgba(255,255,255,0.03);
            position: absolute;
            right: 40px;
            top: -30px;
            pointer-events: none;
        }

        .ai-section .section-label {
            color: var(--gold);
        }

        .ai-section .section-title {
            color: white;
        }

        .ai-content-wrapper {
            max-width: 800px;
            margin: 0 auto;
            text-align: center;
            padding: 40px 20px;
        }

        .ai-description {
            color: #9ca3af;
            font-size: 1.1rem;
            line-height: 1.6;
            margin-bottom: 30px;
        }

        .ai-btn-primary {
            background: linear-gradient(135deg, #f59e0b, #eab308);
            color: #111827;
            font-size: 1rem;
            font-weight: 600;
            border: none;
            border-radius: 8px;
            padding: 12px 32px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(245, 158, 11, 0.3);
        }

        .ai-btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(245, 158, 11, 0.5);
        }

        /* ── FOOTER ──────────────────────────────────────── */
        footer {
            text-align: center;
            padding: 24px;
            background: var(--light);
            color: var(--muted);
            font-size: 14px;
            border-top: 1px solid var(--border);
        }

        /* ── FLOATING WIDGET ─────────────────────────────── */
        #ai-fab {
            position: fixed;
            bottom: 30px;
            right: 30px;
            z-index: 999;
        }

        #fab-btn {
            width: 58px;
            height: 58px;
            border-radius: 50%;
            background: var(--red);
            color: white;
            border: none;
            font-size: 26px;
            cursor: pointer;
            box-shadow: 0 6px 24px rgba(192,57,43,0.45);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: transform 0.25s, background 0.2s;
            position: relative;
        }

        #fab-btn:hover {
            transform: scale(1.08);
            background: #a93226;
        }

        #fab-btn .fab-pulse {
            position: absolute;
            top: -4px;
            right: -4px;
            width: 14px;
            height: 14px;
            background: var(--gold);
            border-radius: 50%;
            border: 2px solid var(--paper);
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%,100% {
                transform: scale(1);
                opacity: 1;
            }

            50% {
                transform: scale(1.3);
                opacity: 0.7;
            }
        }

        #fab-menu {
            display: none;
            position: absolute;
            bottom: 68px;
            right: 0;
            background: white;
            border-radius: 14px;
            box-shadow: 0 12px 40px rgba(0,0,0,0.18);
            padding: 10px;
            width: 230px;
            border: 1px solid var(--border);
            animation: slideUp 0.2s ease;
        }

        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(10px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        #fab-menu.open {
            display: block;
        }

        .fab-menu-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 14px;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            color: var(--ink);
            font-size: 14px;
            font-weight: 500;
            transition: background 0.15s;
        }

        .fab-menu-item:hover {
            background: var(--paper);
        }

        .fab-menu-item .fmi-icon {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
            background: #fef9e7;
        }

        .fab-menu-title {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: var(--muted);
            padding: 6px 14px 2px;
        }

        /* ── LOGIN POPUP ─────────────────────────────── */
        .login-popup-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(26,26,46,0.65);
            z-index: 1000;
            align-items: center;
            justify-content: center;
            backdrop-filter: blur(4px);
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .login-popup-overlay.open {
            display: flex;
            opacity: 1;
        }

        .login-popup-box {
            background: white;
            border-radius: 18px;
            width: 90%;
            max-width: 420px;
            padding: 36px 28px;
            text-align: center;
            box-shadow: 0 24px 64px rgba(0,0,0,0.22);
            transform: translateY(20px) scale(0.97);
            transition: transform 0.3s ease;
        }

        .login-popup-overlay.open .login-popup-box {
            transform: translateY(0) scale(1);
        }

        .login-popup-icon {
            font-size: 52px;
            margin-bottom: 16px;
        }

        .login-popup-title {
            font-family: 'Playfair Display', serif;
            font-weight: 700;
            font-size: 26px;
            color: var(--ink);
            margin-bottom: 12px;
        }

        .login-popup-desc {
            font-size: 15px;
            color: var(--muted);
            line-height: 1.6;
            margin-bottom: 28px;
        }

        .login-popup-actions {
            display: flex;
            gap: 12px;
            justify-content: center;
        }

        .login-popup-btn {
            padding: 12px 24px;
            border-radius: 8px;
            font-weight: 600;
            font-size: 15px;
            cursor: pointer;
            border: none;
            transition: all 0.2s;
            flex: 1;
        }

        .btn-cancel {
            background: #f1f3f5;
            color: #495057;
        }

        .btn-cancel:hover {
            background: #e9ecef;
            color: var(--ink);
        }

        .btn-confirm {
            background: var(--red);
            color: white;
            box-shadow: 0 4px 12px rgba(192, 57, 43, 0.25);
        }

        .btn-confirm:hover {
            background: #a93226;
            transform: translateY(-1px);
        }

        /* ── RESPONSIVE ──────────────────────────────────── */
        @media (max-width: 860px) {
            .hero {
                grid-template-columns: 1fr;
                padding: 50px 30px;
            }

            .hero::before {
                display: none;
            }

            .course-grid,
            .posts-container,
            .pricing-grid {
                grid-template-columns: 1fr;
            }

            .courses,
            .pricing-section,
            .ai-section,
            .posts-section {
                padding: 60px 24px;
            }

            header {
                padding: 14px 24px;
            }

            .login-popup-actions {
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<jsp:include page="/jsp/header.jsp"/>

<section class="hero">
    <div class="hero-text">
        <h1>
            Master <em>Chinese</em><br>
            & <em>Japanese</em><br>
            with <em>AI Assistant</em><br>
            and <em>Mentor</em>
        </h1>

        <p>
            Learn languages smarter with personalized roadmaps,
            instant corrections, and AI-powered mentors.
        </p>

        <div class="hero-cta">
            <a href="jsp/register.jsp" class="btn-primary">
                Start for Free
            </a>

            <a href="#ai-features" class="btn-outline">
                Explore AI →
            </a>
        </div>
    </div>

    <div class="hero-chars">
        <div class="char-card cn" onclick="speak('你好', 'zh-CN')">
            <span class="kanji">你好</span>
            <span class="romanji">nǐ hǎo</span>
        </div>

        <div class="char-card jp" onclick="speak('こんにちは', 'ja-JP')">
            <span class="kanji">こんにちは</span>
            <span class="romanji">konnichiwa</span>
        </div>

        <div class="char-card cn" onclick="speak('学习', 'zh-CN')">
            <span class="kanji">学习</span>
            <span class="romanji">xuéxí</span>
        </div>

        <div class="char-card jp" onclick="speak('勉強', 'ja-JP')">
            <span class="kanji">勉強</span>
            <span class="romanji">benkyō</span>
        </div>
    </div>
</section>

<section class="courses">
    <p class="section-label">Learning Programs</p>

    <h2 class="section-title">
        Choose Your Language
    </h2>

    <div class="course-grid">

        <div class="course-box cn">
            <span class="icon flag-emoji">🇨🇳</span>

            <h2>Chinese</h2>

            <p>
                Learn Mandarin from beginner to advanced levels
                with structured lessons, pinyin, and Chinese characters.
            </p>

            <a href="jsp/register.jsp">
                Start Learning
            </a>
        </div>

        <div class="course-box jp">
            <span class="icon flag-emoji">🇯🇵</span>

            <h2>Japanese</h2>

            <p>
                Master Hiragana, Katakana, and Kanji step by step
                with a clear JLPT learning roadmap.
            </p>

            <a href="jsp/register.jsp">
                Start Learning
            </a>
        </div>

        <div class="course-box test">
            <span class="icon">🤖</span>

            <h2>Placement Test</h2>

            <p>
                Identify your current level so the AI can recommend
                the best learning path for you.
            </p>

            <a href="jsp/register.jsp">
                Take the Test
            </a>
        </div>

    </div>
</section>

<section class="pricing-section" id="service-packages">
    <p class="section-label">Service Packages</p>

    <h2 class="section-title">
        SinoNihon Service Plans
    </h2>

    <div class="pricing-grid">
        <% if (servicePackages != null && !servicePackages.isEmpty()) {
            for (int i = 0; i < servicePackages.size(); i++) {
                ServicePackage p = servicePackages.get(i);
                boolean featured = i == 1;
        %>
        <div class="pricing-card <%= featured ? "featured" : "" %>">
            <% if (featured) { %>
            <div class="pricing-badge">Popular</div>
            <% } %>

            <h3><%= p.getName() %></h3>

            <p class="pricing-desc">
                <%= p.getDescription() != null ? p.getDescription() : "Unlock the advanced learning experience on SinoNihon." %>
            </p>

            <div class="pricing-price"><%= String.format("%,d", p.getPrice()) %> ₫</div>
            <div class="pricing-duration"><%= p.getDurationDays() %> days of access</div>

            <ul class="pricing-features">
                <li>Secure payment via VNPay</li>
                <li>Automatic activation after successful payment</li>
                <li>Remaining access is extended when you renew early</li>
            </ul>

            <a href="<%= packageHref %>"><%= currentUser == null ? "Sign up to buy" : "Buy this plan" %></a>
        </div>
        <% }
        } else { %>
        <p style="grid-column: 1 / -1; text-align:center; color: var(--muted);">
            No service plans are available yet. Please rerun the SQL script to seed plan data.
        </p>
        <% } %>
    </div>
</section>

<section class="posts-section">

    <p class="section-label">
        News & Careers
    </p>

    <h2 class="section-title">
        FPTU Insights
    </h2>

    <div class="posts-container">

        <%
            List<Post> posts = (List<Post>) request.getAttribute("posts");

            if (posts != null && !posts.isEmpty()) {
                for (int i = 0; i < posts.size(); i++) {
                    Post p = posts.get(i);
        %>

        <div class="post-card">

            <h3>
                <%= p.getTitle() != null
                        ? p.getTitle()
                        : "SinoNihon News" %>
            </h3>

            <p>
                <%= p.getSummary() != null
                        ? p.getSummary()
                        : "" %>
            </p>

            <div class="hashtags">
                <%= p.getHashtag() != null
                        ? p.getHashtag()
                        : "" %>
            </div>
            <a href="<%=request.getContextPath()%>/post?id=<%=i%>" class="read-more">
                Read More ➔
            </a>

        </div>

        <%
            }
        } else {
        %>

        <p style="text-align:center; width:100%; color: var(--muted);">
            No posts available yet.
            Please check your data source again.
        </p>

        <%
            }
        %>

    </div>
</section>

<section class="ai-section" id="ai-features">

    <div class="ai-content-wrapper">

        <p class="section-label">
            ✦ POWERED BY AI
        </p>

        <h2 class="section-title">
            SinoNihon AI Assistant
        </h2>

        <p class="ai-description">
            Discover a complete AI-powered learning assistant:
            create personalized study roadmaps, analyze grammar mistakes,
            and get instant answers for Chinese and Japanese learning anytime.
        </p>

        <button class="ai-btn-primary"
                onclick="showLoginPopup()">

            ✨ Try It Now
        </button>

    </div>
</section>

<footer>
    © 2026 SinoNihon. All rights reserved.
</footer>

<div id="ai-fab">

    <div id="fab-menu">

        <div class="fab-menu-title">
            AI Assistant
        </div>

        <div class="fab-menu-item ai-all-in-one"
             onclick="showLoginPopup()"
             style="cursor: pointer;">

            <div class="fmi-icon">🌟</div>

            <div>

                <div style="font-weight:600">
                    All-in-One AI Assistant
                </div>

                <div style="font-size:12px;color:var(--muted)">
                    Roadmaps, Corrections & Free Q&A
                </div>

            </div>

        </div>

    </div>

    <button id="fab-btn"
            onclick="toggleFab()"
            title="AI Assistant">

        🤖
        <span class="fab-pulse"></span>
    </button>
</div>

<div class="login-popup-overlay"
     id="loginPopup"
     onclick="closeLoginPopup(event)">

    <div class="login-popup-box">

        <div class="login-popup-icon">
            🔒
        </div>

        <h3 class="login-popup-title">
            Login Required
        </h3>

        <p class="login-popup-desc">
            Please log in to experience the
            all-in-one AI Assistant feature of SinoNihon.
        </p>

        <div class="login-popup-actions">

            <button class="login-popup-btn btn-cancel"
                    onclick="closeLoginPopup(event, true)">

                Maybe Later
            </button>

            <button class="login-popup-btn btn-confirm"
                    onclick="goToLogin()">

                Login Now
            </button>

        </div>

    </div>
</div>

<script>

    /* ── FAB ── */
    let fabOpen = false;

    function toggleFab() {
        fabOpen = !fabOpen;
        document.getElementById('fab-menu').classList.toggle('open', fabOpen);
    }

    function closeFab() {
        if (!fabOpen) return;
        fabOpen = false;
        document.getElementById('fab-menu').classList.remove('open');
    }

    document.addEventListener('click', function(e) {
        if (!document.getElementById('ai-fab').contains(e.target)) {
            closeFab();
        }
    });

    /* ── LOGIN POPUP ── */
    function showLoginPopup() {
        closeFab();
        setTimeout(() => {
            document.getElementById('loginPopup').classList.add('open');
        }, 50);
    }

    function closeLoginPopup(e, isCancelBtn = false) {
        if (isCancelBtn || e.target === document.getElementById('loginPopup')) {
            document.getElementById('loginPopup').classList.remove('open');
        }
    }

    function goToLogin() {
        window.location.href = '<%= request.getContextPath() %>/jsp/login.jsp';
    }

    /* ── TEXT TO SPEECH FEATURE ── */
    function speak(text, lang) {
        if ('speechSynthesis' in window) {
            // Ngắt âm thanh cũ đang phát ngay lập tức nếu người dùng click liên tục
            window.speechSynthesis.cancel();

            let utterance = new SpeechSynthesisUtterance(text);
            utterance.lang = lang; // Gán ngôn ngữ chuẩn ('zh-CN' hoặc 'ja-JP')
            utterance.rate = 0.9;  // Tốc độ 0.9 giúp giọng đọc rõ ràng, tự nhiên

            window.speechSynthesis.speak(utterance);
        } else {
            console.error("Trình duyệt không hỗ trợ Web Speech API.");
        }
    }

</script>

</body>
</html>
