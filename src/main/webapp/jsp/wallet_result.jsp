<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.WalletTransaction" %>
<%
    boolean validSignature = Boolean.TRUE.equals(request.getAttribute("validSignature"));
    boolean paymentSuccess = Boolean.TRUE.equals(request.getAttribute("paymentSuccess"));
    WalletTransaction transaction = (WalletTransaction) request.getAttribute("transaction");
    String responseCode = (String) request.getAttribute("responseCode");
    Long amount = (Long) request.getAttribute("amount");
    if (amount == null) amount = 0L;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Kết quả giao dịch | SinoNihon</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            margin: 0;
            font-family: 'Inter', sans-serif;
            background: #f3f4f6; /* Nền xám nhạt toàn màn hình */
            color: #1f2937;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }

        .receipt-card {
            background: #fff;
            width: 100%;
            max-width: 450px;
            border-radius: 20px;
            padding: 40px 30px;
            box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.1);
            text-align: center;
            box-sizing: border-box;
        }

        .icon-circle {
            width: 80px; height: 80px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            margin: 0 auto 20px; font-size: 40px;
        }
        .icon-success { background: #d1fae5; color: #059669; }
        .icon-error { background: #fef2f2; color: #dc2626; }
        .icon-warning { background: #fef3c7; color: #d97706; }

        h2 { margin: 0 0 10px; font-size: 24px; color: #111827; }
        p { color: #6b7280; font-size: 15px; margin: 0 0 20px; line-height: 1.5; }

        .amount { font-size: 32px; font-weight: 700; color: #111827; margin: 20px 0; }

        .meta-box {
            background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 12px;
            padding: 15px; text-align: left; font-size: 14px; margin-bottom: 25px;
        }
        .meta-row { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .meta-row:last-child { margin-bottom: 0; }
        .meta-label { color: #6b7280; }
        .meta-value { font-weight: 600; color: #374151; font-family: monospace; font-size: 13px;}

        .btn-back {
            display: block; width: 100%; background: #4338ca; color: white;
            border: none; border-radius: 8px; padding: 14px; font-size: 16px;
            font-weight: 600; text-decoration: none; transition: background 0.2s;
            box-sizing: border-box;
        }
        .btn-back:hover { background: #3730a3; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="receipt-card">
    <% if (!validSignature) { %>
    <div class="icon-circle icon-warning">⚠</div>
    <h2>Giao dịch không hợp lệ</h2>
    <p>Chữ ký xác thực từ VNPay không hợp lệ. Khả năng dữ liệu đã bị can thiệp.</p>
    <% } else if (paymentSuccess) { %>
    <div class="icon-circle icon-success">✓</div>
    <h2>Nạp tiền thành công!</h2>
    <p>Giao dịch hoàn tất. Số dư đã được cộng vào ví.</p>
    <div class="amount">+<%= String.format("%,d", amount) %> ₫</div>
    <% } else { %>
    <div class="icon-circle icon-error">✕</div>
    <h2>Giao dịch thất bại</h2>
    <p>Giao dịch chưa được hoàn tất hoặc đã bị hủy bởi người dùng.<br>Mã lỗi: <strong><%= responseCode != null ? responseCode : "N/A" %></strong></p>
    <% } %>

    <% if (transaction != null) { %>
    <div class="meta-box">
        <div class="meta-row">
            <span class="meta-label">Mã tham chiếu (Ref):</span>
            <span class="meta-value"><%= transaction.getVnpTxnRef() %></span>
        </div>
        <% if (transaction.getVnpTransactionNo() != null) { %>
        <div class="meta-row">
            <span class="meta-label">Mã giao dịch VNPay:</span>
            <span class="meta-value"><%= transaction.getVnpTransactionNo() %></span>
        </div>
        <% } %>
        <div class="meta-row">
            <span class="meta-label">Trạng thái ghi nhận:</span>
            <span class="meta-value"><%= transaction.getStatus() %></span>
        </div>
    </div>
    <% } %>

    <a href="<%=request.getContextPath()%>/dashboard?open=wallet" class="btn-back">Quay lại trang quản lý</a>
</div>

</body>
</html>
