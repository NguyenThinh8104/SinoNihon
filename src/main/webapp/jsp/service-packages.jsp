<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.format.DateTimeFormatter, model.ServicePackage, model.UserSubscription, model.Wallet" %>
<%
    List<ServicePackage> packages = (List<ServicePackage>) request.getAttribute("packages");
    UserSubscription activeSubscription = (UserSubscription) request.getAttribute("activeSubscription");
    Wallet wallet = (Wallet) request.getAttribute("wallet");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Service Plans</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { margin: 0; padding: 24px; font-family: 'Inter', sans-serif; background: #ffffff; color: #111827; }
        .page-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; margin-bottom: 22px; }
        .page-header h2 { margin: 0 0 6px; font-size: 26px; }
        .page-header p { margin: 0; color: #6b7280; line-height: 1.5; }
        .alert { padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 18px; font-weight: 600; }
        .alert-error { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .alert-success { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .current-plan {
            border: 1px solid #dbeafe; background: #eff6ff; color: #1e3a8a;
            border-radius: 8px; padding: 14px 16px; margin-bottom: 22px;
        }
        .current-plan strong { display: block; margin-bottom: 4px; color: #1e40af; }
        .wallet-summary {
            border: 1px solid #bbf7d0; background: #f0fdf4; color: #14532d;
            border-radius: 8px; padding: 14px 16px; margin-bottom: 22px;
            display: flex; align-items: center; justify-content: space-between; gap: 16px;
        }
        .wallet-summary strong { display: block; font-size: 18px; color: #166534; }
        .wallet-summary a { color: #1d4ed8; font-weight: 700; text-decoration: none; }
        .packages-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 18px; }
        .package-card {
            border: 1px solid #e5e7eb; border-radius: 8px; padding: 22px; background: #fff;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06); display: flex; flex-direction: column; min-height: 310px;
            transition: border-color 0.2s, box-shadow 0.25s, transform 0.25s;
        }
        .package-card:hover { border-color: #2563eb; box-shadow: 0 12px 28px rgba(37, 99, 235, 0.16); transform: translateY(-4px); }
        .badge { align-self: flex-start; background: #dbeafe; color: #1d4ed8; border-radius: 999px; padding: 5px 10px; font-size: 12px; font-weight: 700; margin-bottom: 12px; }
        .package-card h3 { margin: 0; font-size: 20px; }
        .description { color: #4b5563; line-height: 1.55; min-height: 72px; margin: 14px 0; }
        .price { font-size: 32px; font-weight: 800; margin: 6px 0 2px; }
        .duration { color: #6b7280; font-size: 14px; margin-bottom: 18px; }
        .features { list-style: none; padding: 0; margin: 0 0 22px; color: #374151; font-size: 14px; line-height: 1.9; flex: 1; }
        .features li::before { content: "✓"; color: #059669; font-weight: 800; margin-right: 8px; }
        .buy-btn {
            width: 100%; border: 0; border-radius: 8px; padding: 13px 14px; cursor: pointer;
            background: #111827; color: #fff; font-weight: 700; font-size: 15px; font-family: inherit;
            transition: background 0.2s, box-shadow 0.2s, transform 0.15s;
        }
        .package-card:hover .buy-btn,
        .buy-btn:hover { background: #1d4ed8; box-shadow: 0 8px 18px rgba(37, 99, 235, 0.22); transform: translateY(-1px); }
        .empty { color: #6b7280; border: 1px dashed #d1d5db; border-radius: 8px; padding: 28px; }
        @media (max-width: 980px) { .packages-grid { grid-template-columns: 1fr; } .page-header { flex-direction: column; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page-header">
    <div>
        <h2>Service Plans</h2>
        <p>Choose the plan that fits your learning goals and pay directly from your wallet balance.</p>
    </div>
</div>

<% if (error != null) { %><div class="alert alert-error"><%= error %></div><% } %>
<% if (success != null) { %><div class="alert alert-success"><%= success %></div><% } %>

<% if (activeSubscription != null) { %>
<div class="current-plan">
    <strong>Current plan: <%= activeSubscription.getPackageName() %></strong>
    Valid until <%= activeSubscription.getEndDate() != null ? activeSubscription.getEndDate().format(formatter) : "-" %>.
</div>
<% } %>

<div class="wallet-summary">
    <div>
        <span>Số dư ví hiện tại</span>
        <strong><%= wallet != null ? String.format("%,d", wallet.getBalance()) : "0" %> ₫</strong>
    </div>
    <a href="<%=request.getContextPath()%>/dashboard?open=wallet" target="_top">Nạp thêm</a>
</div>

<% if (packages == null || packages.isEmpty()) { %>
<div class="empty">No service plans are available yet. Please run the SQL seed section to create default plans.</div>
<% } else { %>
<div class="packages-grid">
    <% for (int i = 0; i < packages.size(); i++) {
        ServicePackage p = packages.get(i);
        boolean featured = i == 1;
    %>
    <div class="package-card <%= featured ? "featured" : "" %>">
        <% if (featured) { %><div class="badge">Popular</div><% } %>
        <h3><%= p.getName() %></h3>
        <p class="description"><%= p.getDescription() != null ? p.getDescription() : "Unlock advanced learning access on SinoNihon." %></p>
        <div class="price"><%= String.format("%,d", p.getPrice()) %> ₫</div>
        <div class="duration"><%= p.getDurationDays() %> days of access</div>
        <ul class="features">
            <li>Thanh toán bằng số dư ví</li>
            <li>Kích hoạt tự động sau khi mua thành công</li>
            <li>Remaining access is extended if you already have a plan</li>
        </ul>
        <form method="post" action="<%=request.getContextPath()%>/service-packages" target="_top">
            <input type="hidden" name="packageCode" value="<%= p.getCode() %>">
            <button type="submit" class="buy-btn">Mua bằng ví</button>
        </form>
    </div>
    <% } %>
</div>
<% } %>
</body>
</html>
