<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User" %>
<%@ page import="model.UserSubscription" %>
<%@ page import="java.util.Map" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    Map<String, Integer> stats = (Map<String, Integer>) request.getAttribute("dashboardStats");
    Map<String, Long> adminMetrics = (Map<String, Long>) request.getAttribute("adminMetrics");
    String role = user.getRole() != null ? user.getRole() : "Learner";
    boolean isAdmin = "Admin".equalsIgnoreCase(role);
    boolean isMentor = "Mentor".equalsIgnoreCase(role);
    boolean isStaff = isAdmin || isMentor;
    UserSubscription activeSubscription = (UserSubscription) request.getAttribute("activeSubscription");
    boolean hasPaidAccess = activeSubscription != null || isStaff;
    boolean showNewUserFlow = Boolean.TRUE.equals(session.getAttribute("showNewUserFlow")) && !isStaff;
    if (showNewUserFlow) {
        session.removeAttribute("showNewUserFlow");
    }

    int totalUsers = stats != null && stats.get("totalUsers") != null ? stats.get("totalUsers") : 0;
    int totalLearners = stats != null && stats.get("totalLearners") != null ? stats.get("totalLearners") : 0;
    int totalMentors = stats != null && stats.get("totalMentors") != null ? stats.get("totalMentors") : 0;
    int totalCourses = stats != null && stats.get("totalCourses") != null ? stats.get("totalCourses") : 0;
    int totalLessons = stats != null && stats.get("totalLessons") != null ? stats.get("totalLessons") : 0;
    int totalTests = stats != null && stats.get("totalTests") != null ? stats.get("totalTests") : 0;
    int dictationVideos = stats != null && stats.get("dictationVideos") != null ? stats.get("dictationVideos") : 0;
    int listeningAudios = stats != null && stats.get("listeningAudios") != null ? stats.get("listeningAudios") : 0;
    int communityPosts = stats != null && stats.get("communityPosts") != null ? stats.get("communityPosts") : 0;
    int completedLessons = stats != null && stats.get("completedLessons") != null ? stats.get("completedLessons") : 0;
    int completedDictations = stats != null && stats.get("completedDictations") != null ? stats.get("completedDictations") : 0;

    long adminTotalUsers = adminMetrics != null && adminMetrics.get("totalUsers") != null ? adminMetrics.get("totalUsers") : totalUsers;
    long adminTotalLearners = adminMetrics != null && adminMetrics.get("totalLearners") != null ? adminMetrics.get("totalLearners") : totalLearners;
    long adminTotalMentors = adminMetrics != null && adminMetrics.get("totalMentors") != null ? adminMetrics.get("totalMentors") : totalMentors;
    long newUsersThisMonth = adminMetrics != null && adminMetrics.get("newUsersThisMonth") != null ? adminMetrics.get("newUsersThisMonth") : 0L;
    long totalRevenue = adminMetrics != null && adminMetrics.get("totalRevenue") != null ? adminMetrics.get("totalRevenue") : 0L;
    long successfulPackagePayments = adminMetrics != null && adminMetrics.get("successfulPackagePayments") != null ? adminMetrics.get("successfulPackagePayments") : 0L;
    long courseParticipants = adminMetrics != null && adminMetrics.get("courseParticipants") != null ? adminMetrics.get("courseParticipants") : 0L;
    long completedLessonRecords = adminMetrics != null && adminMetrics.get("completedLessonRecords") != null ? adminMetrics.get("completedLessonRecords") : 0L;
    long activeSubscriptions = adminMetrics != null && adminMetrics.get("activeSubscriptions") != null ? adminMetrics.get("activeSubscriptions") : 0L;
    long availablePlans = adminMetrics != null && adminMetrics.get("availablePlans") != null ? adminMetrics.get("availablePlans") : 0L;

    Object walletBalanceObj = request.getAttribute("dashboardWalletBalance");
    long walletBalance = walletBalanceObj instanceof Number ? ((Number) walletBalanceObj).longValue() : 0L;
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SinoNihon | Dashboard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Playfair+Display:ital,wght@0,500;0,600;0,700;1,600&display=swap" rel="stylesheet">
    <style>
        :root {
            --ink: #1a1a2e;
            --paper: #f7f4ef;
            --red: #c0392b;
            --gold: #e8a020;
            --teal: #16817a;
            --light: #ffffff;
            --muted: #77736f;
            --border: #e2ddd6;
            --shadow: 0 8px 32px rgba(26, 26, 46, 0.10);
            --sidebar-width: 260px;
            --sidebar-collapsed-width: 70px;
            --header-height: 66px;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Be Vietnam Pro', sans-serif;
            background: var(--paper);
            color: var(--ink);
            overflow: hidden;
        }

        a { color: inherit; }

        .wrapper {
            display: grid;
            grid-template-columns: var(--sidebar-width) minmax(0, 1fr);
            width: 100vw;
            height: 100vh;
            transition: grid-template-columns 0.25s ease;
        }

        .wrapper.collapsed {
            grid-template-columns: var(--sidebar-collapsed-width) minmax(0, 1fr);
        }

        .sidebar {
            background: var(--light);
            color: var(--ink);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            overflow-y: auto;
            overflow-x: hidden;
            box-shadow: 6px 0 24px rgba(26, 26, 46, 0.06);
        }

        .sidebar-header {
            min-height: var(--header-height);
            display: flex;
            align-items: center;
            padding: 14px 18px;
            border-bottom: 1px solid var(--border);
            white-space: nowrap;
        }

        .brand-link,
        .sidebar-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            text-decoration: none;
            color: var(--ink);
            width: 100%;
            overflow: hidden;
            white-space: nowrap;
        }

        .sidebar-logo {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
            flex: 0 0 40px;
            border: 1px solid rgba(192, 57, 43, 0.24);
            box-shadow: 0 4px 14px rgba(26, 26, 46, 0.12);
        }

        .brand-title,
        .brand-text {
            font-family: 'Playfair Display', serif;
            font-size: 23px;
            font-weight: 600;
            line-height: 1.2;
            letter-spacing: 0.3px;
        }

        .brand-title span,
        .brand-accent { color: var(--red); }

        .brand-subtitle {
            color: var(--muted);
            font-size: 11px;
            margin-top: 6px;
            letter-spacing: 0.2px;
        }

        .wrapper.collapsed .brand-title,
        .wrapper.collapsed .brand-text,
        .wrapper.collapsed .brand-subtitle,
        .wrapper.collapsed .nav-item span:not(.nav-icon),
        .wrapper.collapsed .nav-label,
        .wrapper.collapsed .side-note {
            display: none;
        }

        .wrapper.collapsed .sidebar-header,
        .wrapper.collapsed .nav-item {
            justify-content: center;
        }

        .wrapper.collapsed .sidebar-header {
            padding: 12px 0;
        }

        .wrapper.collapsed .sidebar-brand {
            justify-content: center;
        }

        .wrapper.collapsed .sidebar-logo {
            margin: 0 auto;
        }

        .nav-list {
            padding: 18px 12px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .nav-label {
            color: var(--muted);
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            padding: 18px 10px 8px;
        }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 12px;
            min-height: 49px;
            color: #3f3a36;
            text-decoration: none;
            border: 1px solid transparent;
            border-radius: 8px;
            padding: 12px 14px;
            font-size: 15px;
            font-weight: 600;
            transition: background 0.18s, border-color 0.18s, color 0.18s, transform 0.18s, box-shadow 0.18s;
            white-space: nowrap;
        }

        .nav-item:hover {
            background: #fff8f0;
            border-color: var(--border);
            color: var(--red);
            transform: translateX(2px);
        }

        .nav-item.active {
            background: var(--ink);
            color: var(--light);
            border-color: var(--ink);
            box-shadow: 0 8px 20px rgba(26, 26, 46, 0.16);
        }

        .nav-icon {
            width: 24px;
            height: 24px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: transparent;
            flex: 0 0 24px;
            font-size: 17px;
            text-align: center;
        }

        .nav-item.active .nav-icon {
            background: transparent;
        }

        .side-note {
            margin: auto 12px 18px;
            border: 1px solid var(--border);
            background: var(--paper);
            border-radius: 8px;
            padding: 14px;
        }

        .side-note strong {
            display: block;
            font-size: 13px;
            margin-bottom: 6px;
        }

        .side-note p {
            color: var(--muted);
            font-size: 12px;
            line-height: 1.55;
        }

        .main-wrapper {
            min-width: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        .top-header {
            height: var(--header-height);
            background: var(--light);
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 28px;
            z-index: 10;
            box-shadow: 0 1px 10px rgba(15, 23, 42, 0.06);
        }

        .menu-toggle {
            width: 40px;
            height: 40px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border: 1px solid var(--border);
            border-radius: 8px;
            cursor: pointer;
            color: var(--ink);
            background: var(--light);
            font-size: 20px;
            user-select: none;
        }

        .menu-toggle:hover {
            border-color: var(--ink);
        }

        .user-menu { position: relative; }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 12px;
            cursor: pointer;
            padding: 6px 10px;
            border-radius: 8px;
        }

        .user-profile:hover { background: var(--paper); }

        .avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #4f46e5;
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
        }

        .user-info { display: flex; flex-direction: column; }
        .user-name { font-size: 14px; font-weight: 700; }
        .user-role { font-size: 12px; color: var(--muted); }

        .dropdown-menu {
            position: absolute;
            top: calc(100% + 10px);
            right: 0;
            background: var(--light);
            border: 1px solid var(--border);
            border-radius: 8px;
            box-shadow: var(--shadow);
            width: 220px;
            display: none;
            flex-direction: column;
            overflow: hidden;
            z-index: 20;
        }

        .dropdown-menu.active { display: flex; }

        .dropdown-item {
            padding: 12px 16px;
            color: var(--ink);
            text-decoration: none;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .dropdown-item:hover { background: var(--paper); color: var(--red); }
        .dropdown-divider { height: 1px; background: var(--border); margin: 4px 0; }
        .text-danger { color: #c0392b !important; }

        .content-area {
            flex: 1;
            position: relative;
            overflow-y: auto;
            padding: 34px;
            background: #f4f6f8;
        }

        .welcome-screen {
            width: 100%;
            max-width: 1180px;
            margin: 0 auto;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        .alert-box {
            border-radius: 8px;
            padding: 12px 14px;
            font-size: 13px;
            font-weight: 600;
        }

        .alert-success { background: #effaf2; color: #16817a; border: 1px solid rgba(22, 129, 122, 0.25); }
        .alert-error { background: #fff4f1; color: #8f2a20; border: 1px solid rgba(192, 57, 43, 0.25); }

        .hero {
            position: relative;
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 14px;
            background: linear-gradient(135deg, #fff8f0 0%, #ffffff 100%);
            box-shadow: var(--shadow);
            padding: 34px;
        }

        .hero::before {
            content: "語";
            position: absolute;
            right: -18px;
            top: -64px;
            font-family: 'Playfair Display', serif;
            font-size: 250px;
            font-weight: 700;
            line-height: 1;
            color: rgba(192, 57, 43, 0.055);
            pointer-events: none;
        }

        .hero-top {
            position: relative;
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 22px;
            z-index: 1;
        }

        .eyebrow {
            color: var(--muted);
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1.6px;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .hero h1 {
            font-family: 'Playfair Display', serif;
            font-size: 42px;
            line-height: 1.15;
            margin-bottom: 12px;
        }

        .hero h1 em {
            color: var(--red);
            font-style: italic;
        }

        .hero p {
            color: #555;
            font-size: 15.5px;
            line-height: 1.75;
            max-width: 700px;
        }

        .date-time {
            background: var(--light);
            border: 1px solid var(--border);
            border-radius: 8px;
            box-shadow: 0 6px 20px rgba(26, 26, 46, 0.07);
            padding: 12px 14px;
            min-width: 190px;
            text-align: right;
        }

        .clock {
            display: block;
            font-size: 24px;
            font-weight: 700;
            color: var(--red);
        }

        .today { color: var(--muted); font-size: 12px; }

        .hero-actions,
        .quick-links {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 20px;
            position: relative;
            z-index: 1;
        }

        .btn-primary,
        .btn-outline,
        .quick-link {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 42px;
            padding: 10px 16px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
            transition: transform 0.18s, background 0.18s, border-color 0.18s;
        }

        .btn-primary {
            background: var(--red);
            color: var(--light);
            border: 1px solid var(--red);
        }

        .btn-primary:hover { background: #a93226; transform: translateY(-1px); }

        .btn-outline,
        .quick-link {
            background: var(--light);
            color: var(--ink);
            border: 1px solid var(--border);
        }

        .btn-outline:hover,
        .quick-link:hover {
            border-color: var(--ink);
            transform: translateY(-1px);
        }

        .flow-modal-overlay {
            position: fixed;
            inset: 0;
            display: none;
            align-items: center;
            justify-content: center;
            background: rgba(26, 26, 46, 0.58);
            z-index: 60;
            padding: 24px;
        }

        .flow-modal-overlay.active { display: flex; }

        .flow-modal {
            width: min(920px, 100%);
            max-height: min(720px, calc(100vh - 48px));
            overflow-y: auto;
            background: var(--light);
            border: 1px solid var(--border);
            border-radius: 12px;
            box-shadow: 0 22px 70px rgba(15, 23, 42, 0.30);
            padding: 26px;
        }

        .flow-modal-head {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            margin-bottom: 18px;
        }

        .flow-modal h2 {
            font-family: 'Playfair Display', serif;
            font-size: 30px;
            line-height: 1.2;
            margin-bottom: 8px;
        }

        .flow-modal p {
            color: #57524d;
            font-size: 14px;
            line-height: 1.65;
        }

        .flow-close {
            border: 1px solid var(--border);
            background: var(--light);
            width: 38px;
            height: 38px;
            border-radius: 8px;
            cursor: pointer;
            font-size: 20px;
            color: var(--ink);
        }

        .flow-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .flow-card {
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 16px;
            background: #fff;
            text-align: left;
            cursor: pointer;
            font: inherit;
            color: inherit;
            transition: border-color 0.18s, transform 0.18s, box-shadow 0.18s;
        }

        .flow-card:hover {
            border-color: var(--red);
            transform: translateY(-2px);
            box-shadow: 0 10px 24px rgba(26, 26, 46, 0.10);
        }

        .flow-card strong {
            display: block;
            margin-bottom: 7px;
            font-size: 15px;
        }

        .flow-card span {
            color: var(--muted);
            font-size: 13px;
            line-height: 1.55;
        }

        .flow-actions {
            display: flex;
            flex-wrap: wrap;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 18px;
        }

        .flow-form {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px;
            margin-top: 10px;
        }

        .flow-field label {
            display: block;
            font-size: 13px;
            font-weight: 800;
            color: var(--ink);
            margin-bottom: 7px;
        }

        .flow-field input,
        .flow-field select,
        .flow-field textarea {
            width: 100%;
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 11px 12px;
            font: inherit;
            background: #fff;
            color: var(--ink);
            box-sizing: border-box;
        }

        .flow-field textarea {
            min-height: 92px;
            resize: vertical;
        }

        .flow-field.full { grid-column: 1 / -1; }

        .flow-result {
            display: none;
            margin-top: 18px;
            padding: 16px;
            border-radius: 8px;
            background: #f8fafc;
            border: 1px solid var(--border);
        }

        .flow-result.active { display: block; }

        @media (max-width: 760px) {
            .flow-grid, .flow-form { grid-template-columns: 1fr; }
            .flow-modal { padding: 20px; }
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
        }

        .stat-card,
        .panel,
        .feature-card {
            background: var(--light);
            border: 1px solid var(--border);
            border-radius: 8px;
            box-shadow: 0 6px 20px rgba(26, 26, 46, 0.06);
        }

        .stat-card {
            padding: 18px;
            position: relative;
            overflow: hidden;
        }

        .stat-card::after {
            content: "";
            position: absolute;
            left: 0;
            right: 0;
            bottom: 0;
            height: 3px;
            background: var(--accent, var(--red));
        }

        .stat-card.teal { --accent: var(--teal); }
        .stat-card.gold { --accent: var(--gold); }
        .stat-card.ink { --accent: var(--ink); }

        .stat-label {
            color: var(--muted);
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1px;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .stat-value {
            font-family: 'Playfair Display', serif;
            font-size: 38px;
            line-height: 1;
            font-weight: 700;
        }

        .stat-note {
            color: #5f5a55;
            font-size: 12px;
            line-height: 1.45;
            margin-top: 10px;
        }

        .section-grid {
            display: grid;
            grid-template-columns: minmax(0, 1.18fr) minmax(300px, 0.82fr);
            gap: 18px;
        }

        .panel { padding: 22px; }

        .panel-head {
            display: flex;
            justify-content: space-between;
            gap: 14px;
            margin-bottom: 16px;
        }

        .panel h2,
        .panel h3 {
            font-family: 'Playfair Display', serif;
            font-size: 24px;
            line-height: 1.2;
        }

        .panel p,
        .task-list {
            color: #57524d;
            font-size: 14px;
            line-height: 1.7;
        }

        .feature-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .feature-card {
            padding: 16px;
            box-shadow: none;
            color: inherit;
            text-decoration: none;
            transition: border-color 0.18s, transform 0.18s;
        }

        .feature-card:hover {
            border-color: var(--teal);
            transform: translateY(-2px);
        }

        .feature-card h4 {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 15px;
            margin-bottom: 8px;
        }

        .feature-card p { font-size: 13px; }

        .task-list { padding-left: 20px; }
        .task-list li + li { margin-top: 8px; }

        #mainFrame {
            width: 100%;
            height: 100%;
            min-height: calc(100vh - 134px);
            border: none;
            display: none;
            border-radius: 10px;
            background: var(--light);
            box-shadow: var(--shadow);
        }

        @media (max-width: 1100px) {
            .wrapper,
            .wrapper.collapsed {
                grid-template-columns: 230px minmax(0, 1fr);
            }

            .stats-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .section-grid,
            .feature-grid { grid-template-columns: 1fr; }
        }

        @media (max-width: 760px) {
            body { overflow: auto; }

            .wrapper,
            .wrapper.collapsed {
                display: block;
                height: auto;
                min-height: 100vh;
            }

            .sidebar {
                border-right: 0;
                border-bottom: 1px solid var(--border);
            }

            .top-header { padding: 0 18px; }
            .content-area { padding: 20px; }
            .hero,
            .panel { padding: 22px; }
            .hero-top { flex-direction: column; }
            .hero h1 { font-size: 32px; }
            .date-time { text-align: left; width: 100%; }
            .stats-grid { grid-template-columns: 1fr; }
            .user-info { display: none; }
        }
    </style>
</head>
<body>

<div class="wrapper" id="appWrapper">
    <aside class="sidebar" id="appSidebar">
        <div class="sidebar-header">
            <jsp:include page="/jsp/sidebar-brand.jsp" />
        </div>

        <div class="nav-list">
            <a href="<%=request.getContextPath()%>/dashboard" class="nav-item active">
                <span class="nav-icon">🏠</span> <span>Dashboard</span>
            </a>
            <a href="<%=request.getContextPath()%>/courses" target="mainFrame" class="nav-item">
                <span class="nav-icon">📚</span> <span>My course</span>
            </a>
            <a href="<%=request.getContextPath()%>/test" target="mainFrame" class="nav-item">
                <span class="nav-icon">📝</span> <span>Test</span>
            </a>
            <a href="<%=request.getContextPath()%>/dictation" target="mainFrame" class="nav-item">
                <span class="nav-icon">🎧</span> <span>Dictation</span>
            </a>
            <a href="<%=request.getContextPath()%>/listening-test" target="mainFrame" class="nav-item">
                <span class="nav-icon">🎵</span> <span>Listening Test</span>
            </a>
            <a href="<%=request.getContextPath()%>/mentor" target="mainFrame" class="nav-item">
                <span class="nav-icon">👨‍🏫</span> <span>Mentor</span>
            </a>
            <a href="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant" target="mainFrame" class="nav-item">
                <span class="nav-icon">🤖</span> <span>AI</span>
            </a>
            <a href="<%=request.getContextPath()%>/community" target="mainFrame" class="nav-item">
                <span class="nav-icon">🌍</span> <span>Community</span>
            </a>
            <a href="<%=request.getContextPath()%>/wallet" target="mainFrame" class="nav-item">
                <span class="nav-icon">💳</span> <span>My Wallets</span>
            </a>
            <a href="<%=request.getContextPath()%>/service-packages" target="mainFrame" class="nav-item">
                <span class="nav-icon">💎</span> <span>Service Plans</span>
            </a>

            <% if (isStaff) { %>
            <div class="nav-label">Administrator</div>
            <a href="<%=request.getContextPath()%>/test?action=upload" target="mainFrame" class="nav-item">
                <span class="nav-icon">📄</span> <span>Make Tests</span>
            </a>
            <a href="<%=request.getContextPath()%>/course-admin" target="mainFrame" class="nav-item">
                <span class="nav-icon">📚</span> <span>Add My Course</span>
            </a>
            <a href="<%=request.getContextPath()%>/dictation?action=add" target="mainFrame" class="nav-item">
                <span class="nav-icon">🎧</span> <span>Add Dictation</span>
            </a>
            <% } %>
        </div>

    </aside>

    <main class="main-wrapper">
        <header class="top-header">
            <button class="menu-toggle" type="button" onclick="toggleSidebar()" title="Thu gọn menu">☰</button>

            <div class="user-menu">
                <div class="user-profile" onclick="toggleDropdown(event)">
                    <div class="avatar"><%= user.getFullName().substring(0, 1).toUpperCase() %></div>
                    <div class="user-info">
                        <span class="user-name"><%= user.getFullName() %></span>
                        <span class="user-role"><%= role %></span>
                    </div>
                </div>

                <div class="dropdown-menu" id="userDropdown">
                    <a href="<%=request.getContextPath()%>/profile" target="mainFrame" class="dropdown-item" onclick="closeDropdown()">
                        <span>👤</span> Hồ sơ cá nhân
                    </a>
                    <a href="<%=request.getContextPath()%>/change-password" target="mainFrame" class="dropdown-item" onclick="closeDropdown()">
                        <span>🔐</span> Đổi mật khẩu
                    </a>
                    <a href="<%=request.getContextPath()%>/progress" target="mainFrame" class="dropdown-item" onclick="closeDropdown()">
                        <span>📊</span> Tiến độ học tập
                    </a>
                    <div class="dropdown-divider"></div>
                    <a href="<%=request.getContextPath()%>/logout" class="dropdown-item text-danger">
                        <span>🚪</span> Đăng xuất
                    </a>
                </div>
            </div>
        </header>

        <div class="content-area">
            <div id="welcomeScreen" class="welcome-screen">
                <c:if test="${not empty flashMessage}">
                    <div class="alert-box alert-${flashType}">
                        <span><c:out value="${flashMessage}"/></span>
                    </div>
                </c:if>

                <section class="hero">
                    <div class="hero-top">
                        <div>
                            <p class="eyebrow"><%= isStaff ? "Admin / Mentor dashboard" : (hasPaidAccess ? "Full Dashboard" : "Free Dashboard") %></p>
                            <h1>Xin chào, <%= user.getFullName() %><br><em><%= isStaff ? "quản lý hiệu quả" : (hasPaidAccess ? "học theo lộ trình đầy đủ" : "khám phá miễn phí") %></em> cùng SinoNihon</h1>
                            <p>
                                <%= isStaff
                                        ? "Nắm nhanh hoạt động của hệ thống, theo dõi tài nguyên học tập và mở các công cụ tạo bài test, dictation, mentor, cộng đồng trong cùng một màn hình."
                                        : (hasPaidAccess
                                            ? "Tài khoản đã kích hoạt gói học. Tiếp tục khóa học, theo dõi tiến độ, nhận mentor feedback và học theo lộ trình cá nhân hóa."
                                            : "Bạn đang ở Free Dashboard. Hãy onboarding cá nhân hóa, làm test đầu vào hoặc nâng cấp gói để mở Full Dashboard theo đúng flow học tập.") %>
                            </p>
                        </div>
                        <div class="date-time">
                            <span class="clock" id="liveClock">--:--:--</span>
                            <span class="today" id="todayDate">Đang tải ngày...</span>
                        </div>
                    </div>
                    <div class="hero-actions">
                        <% if (isStaff) { %>
                        <a class="btn-primary" href="<%=request.getContextPath()%>/test?action=upload" target="mainFrame">Tạo bài test</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/course-admin" target="mainFrame">Thêm My Course</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/dictation?action=add" target="mainFrame">Thêm dictation</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/community" target="mainFrame">Xem cộng đồng</a>
                        <% } else if (!hasPaidAccess) { %>
                        <a class="btn-primary" href="<%=request.getContextPath()%>/service-packages" target="mainFrame">Nâng cấp gói học</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/test" target="mainFrame">Làm test đầu vào</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant" target="mainFrame">Onboarding cá nhân hóa</a>
                        <% } else { %>
                        <a class="btn-primary" href="<%=request.getContextPath()%>/courses" target="mainFrame">Tiếp tục học</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant" target="mainFrame">Hỏi SinoNihon AI</a>
                        <a class="btn-outline" href="<%=request.getContextPath()%>/mentor" target="mainFrame">Tìm mentor</a>
                        <% } %>
                    </div>
                </section>

                <% if (isAdmin) { %>
                <section class="stats-grid">
                    <div class="stat-card">
                        <p class="stat-label">User Statistics</p>
                        <div class="stat-value"><%= adminTotalUsers %></div>
                        <p class="stat-note"><%= adminTotalLearners %> learners, <%= adminTotalMentors %> mentors, <%= newUsersThisMonth %> new this month</p>
                    </div>
                    <div class="stat-card teal">
                        <p class="stat-label">Total Revenue</p>
                        <div class="stat-value"><%= String.format("%,d", totalRevenue) %> ₫</div>
                        <p class="stat-note"><%= successfulPackagePayments %> successful service plan payments</p>
                    </div>
                    <div class="stat-card gold">
                        <p class="stat-label">Course Participants</p>
                        <div class="stat-value"><%= courseParticipants %></div>
                        <p class="stat-note"><%= completedLessonRecords %> completed lesson records across all courses</p>
                    </div>
                    <div class="stat-card ink">
                        <p class="stat-label">Active Plans</p>
                        <div class="stat-value"><%= activeSubscriptions %></div>
                        <p class="stat-note"><%= availablePlans %> service plans currently available</p>
                    </div>
                </section>

                <section class="section-grid">
                    <div class="panel">
                        <div class="panel-head">
                            <div>
                                <p class="eyebrow">Operations Overview</p>
                                <h2>Admin management tools</h2>
                            </div>
                        </div>
                        <div class="feature-grid">
                            <a class="feature-card" href="<%=request.getContextPath()%>/test?action=upload" target="mainFrame">
                                <h4><span>＋</span>Create Test</h4>
                                <p>Upload tests, generate questions, and prepare assessments for learners.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/course-admin" target="mainFrame">
                                <h4><span>本</span>Add My Course</h4>
                                <p>Create courses, add lessons, and attach vocabulary to the learner flow.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/dictation?action=add" target="mainFrame">
                                <h4><span>听</span>Add Dictation</h4>
                                <p>Add videos and sentence segments to expand listening practice.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/service-packages" target="mainFrame">
                                <h4><span>₫</span>Service Plans</h4>
                                <p>Review paid plan access and VNPay purchase flow from the learner side.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/community" target="mainFrame">
                                <h4><span>話</span>Community</h4>
                                <p>Monitor learner discussions and highlighted questions.</p>
                            </a>
                        </div>
                    </div>

                    <div class="panel">
                        <p class="eyebrow">Business Snapshot</p>
                        <h3>Current platform health</h3>
                        <ul class="task-list">
                            <li><strong><%= String.format("%,d", totalRevenue) %> ₫</strong> revenue from successful service plan purchases.</li>
                            <li><strong><%= courseParticipants %></strong> users have joined course learning activity.</li>
                            <li><strong><%= activeSubscriptions %></strong> active paid subscriptions are currently valid.</li>
                            <li><strong><%= totalCourses %></strong> courses with <strong><%= totalLessons %></strong> lessons are available.</li>
                        </ul>
                    </div>
                </section>
                <% } else if (isMentor) { %>
                <section class="stats-grid">
                    <div class="stat-card">
                        <p class="stat-label">Người dùng</p>
                        <div class="stat-value"><%= totalUsers %></div>
                        <p class="stat-note"><%= totalLearners %> học viên, <%= totalMentors %> mentor</p>
                    </div>
                    <div class="stat-card teal">
                        <p class="stat-label">Nội dung học</p>
                        <div class="stat-value"><%= totalCourses %></div>
                        <p class="stat-note"><%= totalLessons %> bài học đang có trong hệ thống</p>
                    </div>
                    <div class="stat-card gold">
                        <p class="stat-label">Bài kiểm tra</p>
                        <div class="stat-value"><%= totalTests %></div>
                        <p class="stat-note">Test dùng để phân loại và luyện tập</p>
                    </div>
                    <div class="stat-card ink">
                        <p class="stat-label">Cộng đồng</p>
                        <div class="stat-value"><%= communityPosts %></div>
                        <p class="stat-note">Bài viết và trao đổi học tập</p>
                    </div>
                </section>

                <section class="section-grid">
                    <div class="panel">
                        <div class="panel-head">
                            <div>
                                <p class="eyebrow">Công cụ vận hành</p>
                                <h2>Chức năng dành cho admin và mentor</h2>
                            </div>
                        </div>
                        <div class="feature-grid">
                            <a class="feature-card" href="<%=request.getContextPath()%>/test?action=upload" target="mainFrame">
                                <h4><span>＋</span>Tạo bài test</h4>
                                <p>Upload đề, sinh câu hỏi và chuẩn bị bài kiểm tra cho học viên.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/course-admin" target="mainFrame">
                                <h4><span>本</span>Thêm My Course</h4>
                                <p>Tạo khóa, thêm bài học và từ vựng cho học viên học theo lộ trình.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/dictation?action=add" target="mainFrame">
                                <h4><span>听</span>Thêm dictation</h4>
                                <p>Bổ sung video và câu nghe chép chính tả cho kho luyện nghe.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/listening-test" target="mainFrame">
                                <h4><span>音</span>Listening Test</h4>
                                <p>Kiểm tra ngân hàng audio luyện nghe và nội dung đã đăng.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/community" target="mainFrame">
                                <h4><span>話</span>Community</h4>
                                <p>Theo dõi trao đổi để nắm nhu cầu và câu hỏi nổi bật.</p>
                            </a>
                        </div>
                    </div>

                    <div class="panel">
                        <p class="eyebrow">Tổng quan tài nguyên</p>
                        <h3>Kho luyện tập hiện có</h3>
                        <ul class="task-list">
                            <li><strong><%= dictationVideos %></strong> video dictation để luyện nghe chép chính tả.</li>
                            <li><strong><%= listeningAudios %></strong> audio listening test cho kỹ năng nghe.</li>
                            <li><strong><%= totalCourses %></strong> khóa học với <strong><%= totalLessons %></strong> bài học.</li>
                            <li><strong><%= totalTests %></strong> bài test có thể giao cho học viên.</li>
                        </ul>
                    </div>
                </section>
                <% } else { %>
                <section class="stats-grid">
                    <div class="stat-card">
                        <p class="stat-label">Bài học đã học</p>
                        <div class="stat-value"><%= completedLessons %></div>
                        <p class="stat-note">Tiếp tục giữ nhịp qua mục Tiến độ</p>
                    </div>
                    <div class="stat-card teal">
                        <p class="stat-label">Dictation hoàn thành</p>
                        <div class="stat-value"><%= completedDictations %></div>
                        <p class="stat-note">Luyện nghe chép chính tả thường xuyên</p>
                    </div>
                    <div class="stat-card gold">
                        <p class="stat-label">Khóa học</p>
                        <div class="stat-value"><%= totalCourses %></div>
                        <p class="stat-note"><%= totalLessons %> bài học tiếng Trung và tiếng Nhật</p>
                    </div>
                    <div class="stat-card ink">
                        <p class="stat-label">Ví của tôi</p>
                        <div class="stat-value" id="walletBalanceTxt"><%= walletBalance %></div>
                        <p class="stat-note">Số dư hiện tại trong hệ thống</p>
                    </div>
                </section>

                <section class="section-grid">
                    <div class="panel">
                        <div class="panel-head">
                            <div>
                                <p class="eyebrow"><%= hasPaidAccess ? "Lộ trình đầy đủ" : "Onboarding cá nhân hóa" %></p>
                                <h2><%= hasPaidAccess ? "Chức năng chính cho người học" : "Bắt đầu từ Free Dashboard" %></h2>
                            </div>
                        </div>
                        <div class="feature-grid">
                            <% if (!hasPaidAccess) { %>
                            <a class="feature-card" href="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant" target="mainFrame">
                                <h4><span>AI</span>Onboarding</h4>
                                <p>Trả lời câu hỏi mục tiêu, ngành nghề và hình thức học để nhận hướng đi cá nhân hóa.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/test" target="mainFrame">
                                <h4><span>✓</span>Test đầu vào</h4>
                                <p>Làm bài test để xác định trình độ hiện tại trước khi chọn lộ trình học.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/mentor" target="mainFrame">
                                <h4><span>人</span>Mentor free</h4>
                                <p>Đặt lịch định hướng miễn phí nếu cần người hỗ trợ chọn lộ trình ban đầu.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/service-packages" target="mainFrame">
                                <h4><span>₫</span>Nâng cấp</h4>
                                <p>Mở Full Dashboard để học theo lộ trình đầy đủ, có tiến độ và mentor feedback.</p>
                            </a>
                            <% } else { %>
                            <a class="feature-card" href="<%=request.getContextPath()%>/courses" target="mainFrame">
                                <h4><span>本</span>Khóa học</h4>
                                <p>Học theo bài, theo ngôn ngữ và xây nền tảng trước khi luyện kỹ năng.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/dictation" target="mainFrame">
                                <h4><span>听</span>Dictation</h4>
                                <p>Luyện nghe chép chính tả để tăng phản xạ âm thanh và độ chính xác.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/test" target="mainFrame">
                                <h4><span>✓</span>Test</h4>
                                <p>Làm bài kiểm tra để xác định trình độ và chọn nhịp học phù hợp.</p>
                            </a>
                            <a class="feature-card" href="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant" target="mainFrame">
                                <h4><span>AI</span>SinoNihon AI</h4>
                                <p>Hỏi đáp, sửa lỗi và gợi ý cách học cá nhân hóa theo mục tiêu của bạn.</p>
                            </a>
                            <% } %>
                        </div>
                    </div>

                    <div class="panel">
                        <p class="eyebrow"><%= hasPaidAccess ? "Gợi ý hôm nay" : "Flow tiếp theo" %></p>
                        <h3><%= hasPaidAccess ? "Học theo chuỗi ngắn" : "Từ khám phá đến tài khoản trả phí" %></h3>
                        <ul class="task-list">
                            <% if (!hasPaidAccess) { %>
                            <li>Hoàn thành <strong>Onboarding cá nhân hóa</strong> để xác định mục tiêu học.</li>
                            <li>Làm <strong>Test đầu vào</strong> hoặc chọn trình độ nếu bạn đã biết nền tảng hiện tại.</li>
                            <li>Chọn <strong>Service Plans</strong> khi muốn học đầy đủ theo lộ trình.</li>
                            <li>Sau khi nâng cấp, hệ thống chuyển sang <strong>Full Dashboard</strong> để học và theo dõi tiến độ.</li>
                            <% } else { %>
                            <li>Mở <strong>Khóa học</strong> và hoàn thành một bài nhỏ trước.</li>
                            <li>Làm một bài <strong>Dictation</strong> hoặc <strong>Listening Test</strong> để luyện nghe.</li>
                            <li>Dùng <strong>SinoNihon AI</strong> để hỏi phần chưa rõ ngay sau khi học.</li>
                            <li>Trao đổi với <strong>Mentor</strong> khi cần chỉnh lộ trình hoặc mục tiêu nghề nghiệp.</li>
                            <% } %>
                        </ul>
                    </div>
                </section>
                <% } %>

                <section class="panel">
                    <p class="eyebrow">Đi nhanh</p>
                    <h3>Truy cập nhanh</h3>
                    <div class="quick-links">
                        <% if (isStaff) { %>
                        <a class="quick-link" href="<%=request.getContextPath()%>/test?action=upload" target="mainFrame">Tạo bài test</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/course-admin" target="mainFrame">Thêm My Course</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/dictation?action=add" target="mainFrame">Thêm dictation</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/listening-test" target="mainFrame">Listening Test</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/community" target="mainFrame">Community</a>
                        <% } else { %>
                        <a class="quick-link" href="<%=request.getContextPath()%>/courses" target="mainFrame">Khóa học</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/progress" target="mainFrame">Tiến độ</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/dictation" target="mainFrame">Dictation</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/mentor" target="mainFrame">Mentor</a>
                        <% } %>
                        <a class="quick-link" href="<%=request.getContextPath()%>/wallet" target="mainFrame">Ví của tôi</a>
                        <a class="quick-link" href="<%=request.getContextPath()%>/service-packages" target="mainFrame">Service Plans</a>
                    </div>
                </section>
            </div>

            <iframe id="mainFrame" name="mainFrame" title="Content Area"></iframe>
        </div>
    </main>
</div>

<div id="newUserFlowModal" class="flow-modal-overlay <%= showNewUserFlow ? "active" : "" %>" aria-modal="true" role="dialog">
    <div class="flow-modal">
        <div class="flow-modal-head">
            <div>
                <p class="eyebrow">Khám phá miễn phí</p>
                <h2>Bắt đầu đúng flow học của SinoNihon</h2>
                <p>Trả lời nhanh 4 câu hỏi định hướng trước. Sau đó bạn sẽ vào Free Dashboard để học thử, test thử trình độ hoặc đặt lịch 1 giờ mentor free.</p>
            </div>
            <button type="button" class="flow-close" onclick="closeNewUserFlow()" aria-label="Đóng">×</button>
        </div>

        <form id="orientationForm" class="flow-form">
            <div class="flow-field full">
                <label>Bạn muốn đạt được ước mơ gì?</label>
                <textarea id="flowDream" required placeholder="VD: làm việc tại Nhật, du học, chuyển ngành, lấy chứng chỉ..."></textarea>
            </div>
            <div class="flow-field">
                <label>Bạn đang quan tâm đến chuyên ngành/lĩnh vực gì?</label>
                <input id="flowField" required placeholder="VD: IT, kinh doanh, điều dưỡng, biên phiên dịch...">
            </div>
            <div class="flow-field">
                <label>Bạn muốn học để đi làm hay nâng cấp kỹ năng/chứng chỉ?</label>
                <select id="flowPurpose" required>
                    <option value="">Chọn mục tiêu học</option>
                    <option value="đi làm đúng chuyên ngành mong muốn">Đi làm đúng chuyên ngành mong muốn</option>
                    <option value="nâng cấp kỹ năng/chứng chỉ">Nâng cấp kỹ năng/chứng chỉ</option>
                    <option value="du học hoặc phỏng vấn">Du học hoặc phỏng vấn</option>
                    <option value="khám phá trước khi quyết định">Khám phá trước khi quyết định</option>
                </select>
            </div>
            <div class="flow-field full">
                <label>Bạn muốn học theo hình thức như nào?</label>
                <select id="flowStyle" required>
                    <option value="">Chọn hình thức học</option>
                    <option value="tự học theo lộ trình">Tự học theo lộ trình</option>
                    <option value="học kèm mentor 1:1">Học kèm mentor 1:1</option>
                    <option value="AI + bài tập luyện hằng ngày">AI + bài tập luyện hằng ngày</option>
                    <option value="kết hợp test, nghe và mentor feedback">Kết hợp test, nghe và mentor feedback</option>
                </select>
            </div>
            <div class="flow-actions" style="grid-column:1/-1; margin-top:4px;">
                <button type="button" class="btn-outline" onclick="closeNewUserFlow()">Để sau</button>
                <button type="submit" class="btn-primary">Xem định hướng free</button>
            </div>
        </form>

        <div id="flowResult" class="flow-result">
            <p class="eyebrow">Free Dashboard</p>
            <h3>Lộ trình thử nghiệm phù hợp với bạn</h3>
            <p id="flowSummary"></p>
        </div>

        <div id="flowTargets" class="flow-grid" style="display:none; margin-top:14px;">
            <button type="button" class="flow-card" data-flow-url="<%=request.getContextPath()%>/courses">
                <strong>Học thử / bài dùng thử</strong>
                <span>Vào My Course để xem bài học mẫu và cách hệ thống ghi nhận tiến độ.</span>
            </button>
            <button type="button" class="flow-card" data-flow-url="<%=request.getContextPath()%>/test">
                <strong>Test thử trình độ</strong>
                <span>Làm bài test đầu vào để biết hiện tại nên bắt đầu ở mức nào.</span>
            </button>
            <button type="button" class="flow-card" data-flow-url="<%=request.getContextPath()%>/ai-assistant?feature=AI_assistant">
                <strong>Câu hỏi định hướng mục tiêu</strong>
                <span>Trả lời mục tiêu, ngành nghề, trình độ và hình thức học mong muốn.</span>
            </button>
            <button type="button" class="flow-card" data-flow-url="<%=request.getContextPath()%>/mentor">
                <strong>Đặt lịch 1h mentor định hướng free</strong>
                <span>Chọn mentor phù hợp nếu bạn muốn được định hướng trực tiếp.</span>
            </button>
        </div>

        <div id="flowUpgradeActions" class="flow-actions" style="display:none;">
            <button type="button" class="btn-outline" onclick="closeNewUserFlow()">Đóng</button>
            <button type="button" class="btn-primary" onclick="openFlowTarget('<%=request.getContextPath()%>/service-packages')">Đăng ký gói học đầy đủ</button>
        </div>
    </div>
</div>

<script>
    function toggleSidebar() {
        document.getElementById("appWrapper").classList.toggle("collapsed");
    }

    function toggleDropdown(event) {
        event.stopPropagation();
        document.getElementById("userDropdown").classList.toggle("active");
    }

    function closeDropdown() {
        document.getElementById("userDropdown").classList.remove("active");
    }

    window.addEventListener("click", function(e) {
        if (!e.target.closest(".user-menu")) {
            closeDropdown();
        }
    });

    const mainFrame = document.getElementById("mainFrame");
    const welcomeScreen = document.getElementById("welcomeScreen");
    const sidebarNavItems = document.querySelectorAll(".nav-list .nav-item");

    function showIframe() {
        welcomeScreen.style.display = "none";
        mainFrame.style.display = "block";
    }

    function showDashboard() {
        mainFrame.style.display = "none";
        mainFrame.removeAttribute("src");
        welcomeScreen.style.display = "flex";
    }

    function setActiveNav(activeLink) {
        sidebarNavItems.forEach(item => item.classList.remove("active"));
        if (activeLink) {
            activeLink.classList.add("active");
        }
    }

    function findSidebarNavByPath(path) {
        return Array.from(sidebarNavItems).find(item => {
            const itemUrl = new URL(item.href, window.location.href);
            return itemUrl.pathname === path;
        });
    }

    function closeNewUserFlow() {
        const modal = document.getElementById("newUserFlowModal");
        if (modal) {
            modal.classList.remove("active");
        }
    }

    function openFlowTarget(url) {
        closeNewUserFlow();
        showIframe();
        mainFrame.src = url;
        const targetUrl = new URL(url, window.location.href);
        setActiveNav(findSidebarNavByPath(targetUrl.pathname));
    }

    document.querySelectorAll(".flow-card[data-flow-url]").forEach(card => {
        card.addEventListener("click", function() {
            openFlowTarget(card.dataset.flowUrl);
        });
    });

    const orientationForm = document.getElementById("orientationForm");
    if (orientationForm) {
        orientationForm.addEventListener("submit", function(e) {
            e.preventDefault();
            const dream = document.getElementById("flowDream").value.trim();
            const field = document.getElementById("flowField").value.trim();
            const purpose = document.getElementById("flowPurpose").value;
            const style = document.getElementById("flowStyle").value;
            document.getElementById("flowSummary").textContent =
                "Mục tiêu của bạn là " + dream + ". Hệ thống sẽ ưu tiên bài học thử liên quan đến "
                + field + ", kiểm tra trình độ hiện tại, rồi gợi ý hướng " + purpose
                + " với hình thức " + style + ".";
            document.getElementById("flowResult").classList.add("active");
            document.getElementById("flowTargets").style.display = "grid";
            document.getElementById("flowUpgradeActions").style.display = "flex";
        });
    }

    document.querySelectorAll('a[target="mainFrame"]').forEach(link => {
        link.addEventListener("click", function() {
            showIframe();
            if (link.classList.contains("nav-item")) {
                setActiveNav(link);
            } else {
                const linkUrl = new URL(link.href, window.location.href);
                setActiveNav(findSidebarNavByPath(linkUrl.pathname));
            }
        });
    });

    document.querySelectorAll('.nav-list .nav-item:not([target]), .sidebar-brand').forEach(link => {
        link.addEventListener("click", function(event) {
            event.preventDefault();
            showDashboard();
            setActiveNav(findSidebarNavByPath(contextPath + "/dashboard"));
            window.history.replaceState({}, document.title, contextPath + "/dashboard");
        });
    });

    const contextPath = "<%=request.getContextPath()%>";
    (function checkParams() {
        const params = new URLSearchParams(window.location.search);
        const openPage = params.get("open");
        if (openPage === "wallet") {
            showIframe();
            mainFrame.src = contextPath + "/wallet";
            setActiveNav(findSidebarNavByPath(contextPath + "/wallet"));
            window.history.replaceState({}, document.title, contextPath + "/dashboard");
        } else if (openPage === "packages") {
            showIframe();
            mainFrame.src = contextPath + "/service-packages";
            setActiveNav(findSidebarNavByPath(contextPath + "/service-packages"));
            window.history.replaceState({}, document.title, contextPath + "/dashboard");
        }
    })();

    function updateLiveTime() {
        const now = new Date();
        document.getElementById("liveClock").textContent =
            String(now.getHours()).padStart(2, "0") + ":" +
            String(now.getMinutes()).padStart(2, "0") + ":" +
            String(now.getSeconds()).padStart(2, "0");
        document.getElementById("todayDate").textContent = now.toLocaleDateString("vi-VN", {
            weekday: "long",
            year: "numeric",
            month: "long",
            day: "numeric"
        });
    }

    (function formatWalletBalance() {
        const balanceEl = document.getElementById("walletBalanceTxt");
        if (balanceEl) {
            const rawValue = parseInt(balanceEl.innerText.trim(), 10) || 0;
            balanceEl.innerText = rawValue.toLocaleString("vi-VN") + " ₫";
        }
    })();

    updateLiveTime();
    setInterval(updateLiveTime, 1000);
</script>

</body>
</html>
