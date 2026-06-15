<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Wallet, model.WalletTransaction, java.util.List, java.time.format.DateTimeFormatter" %>
<%
    Wallet wallet = (Wallet) request.getAttribute("wallet");
    List<WalletTransaction> transactions = (List<WalletTransaction>) request.getAttribute("transactions");
    String error = (String) request.getAttribute("error");
    String success = (String) request.getAttribute("success");
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Ví của tôi</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
        .page-header { margin-bottom: 25px; }
        .page-header h2 { margin: 0 0 5px; font-size: 24px; color: #111827; }

        .alert { padding: 12px 16px; border-radius: 8px; font-size: 14px; margin-bottom: 20px; font-weight: 500; }
        .alert-error { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .alert-success { background: #d1fae5; color: #059669; border: 1px solid #a7f3d0; }

        .balance-card {
            background: linear-gradient(135deg, #4338ca, #6366f1);
            color: white; border-radius: 16px; padding: 25px; margin-bottom: 24px;
            box-shadow: 0 10px 25px -5px rgba(67, 56, 202, 0.3);
        }
        .balance-label { font-size: 14px; opacity: 0.9; margin-bottom: 8px; text-transform: uppercase; letter-spacing: 0.5px; }
        .balance-value { font-size: 36px; font-weight: 700; }

        .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-bottom: 24px;}
        .card { background: #fff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 24px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        .card h3 { margin: 0 0 15px; font-size: 18px; color: #111827; border-bottom: 1px solid #e5e7eb; padding-bottom: 10px;}

        .form-group label { display: block; margin-bottom: 8px; font-size: 14px; font-weight: 500; }
        input[type="number"] {
            width: 100%; padding: 12px 16px; border: 1px solid #d1d5db; border-radius: 8px;
            font-size: 15px; font-family: inherit; box-sizing: border-box; margin-bottom: 15px;
        }
        input[type="number"]:focus { outline: none; border-color: #4338ca; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }

        .quick-amounts { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 20px; }
        .quick-btn {
            background: #f3f4f6; color: #4b5563; border: 1px solid #e5e7eb; border-radius: 20px;
            padding: 8px 16px; cursor: pointer; font-size: 13px; font-weight: 500; transition: all 0.2s;
        }
        .quick-btn:hover { background: #e0e7ff; color: #4338ca; border-color: #c7d2fe; }

        .submit-btn {
            width: 100%; border: none; background: #4338ca; color: #fff; border-radius: 8px;
            padding: 14px; font-size: 15px; font-weight: 600; cursor: pointer; transition: background 0.2s;
        }
        .submit-btn:hover { background: #3730a3; }

        .note { font-size: 13px; color: #6b7280; line-height: 1.6; margin: 10px 0 0; }
        ul.note { padding-left: 20px; }

        /* Table */
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th, td { padding: 12px 10px; border-bottom: 1px solid #f3f4f6; text-align: left; }
        th { color: #6b7280; font-weight: 600; text-transform: uppercase; font-size: 12px;}
        .status { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; display: inline-block; }
        .status-success { background: #d1fae5; color: #059669; }
        .status-pending { background: #fef3c7; color: #d97706; }
        .status-failed { background: #fef2f2; color: #dc2626; }
        .amount-credit { font-weight: 600; color: #059669; }
        .amount-debit { font-weight: 600; color: #dc2626; }
        .amount-neutral { font-weight: 600; color: #6b7280; }

        @media (max-width: 768px) { .grid { grid-template-columns: 1fr; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="page-header">
    <h2>Ví của tôi</h2>
</div>

<% if (error != null) { %> <div class="alert alert-error"><%= error %></div> <% } %>
<% if (success != null) { %> <div class="alert alert-success"><%= success %></div> <% } %>

<div class="balance-card">
    <div class="balance-label">Số dư khả dụng</div>
    <div class="balance-value"><%= wallet != null ? String.format("%,d", wallet.getBalance()) : "0" %> ₫</div>
</div>

<div class="grid">
    <div class="card">
        <h3>Nạp tiền vào ví</h3>
        <form method="post" action="<%=request.getContextPath()%>/wallet" target="_top">
            <input type="hidden" name="action" value="deposit">
            <div class="form-group">
                <label for="amount">Số tiền nạp (VNĐ)</label>
                <input type="number" id="amount" name="amount" min="10000" max="50000000" step="1000" placeholder="Nhập số tiền..." required>
            </div>
            <div class="quick-amounts">
                <button type="button" class="quick-btn" data-amount="50000">50.000</button>
                <button type="button" class="quick-btn" data-amount="100000">100.000</button>
                <button type="button" class="quick-btn" data-amount="200000">200.000</button>
                <button type="button" class="quick-btn" data-amount="500000">500.000</button>
            </div>
            <button type="submit" class="submit-btn">Thanh toán qua VNPay</button>
            <p class="note">Tối thiểu: 10.000 VNĐ - Tối đa: 50.000.000 VNĐ.</p>
        </form>
    </div>

    <div class="card">
        <h3>Hướng dẫn nhanh</h3>
        <ul class="note">
            <li>Chọn số tiền cần nạp và bấm <strong>Thanh toán</strong>.</li>
            <li>Hệ thống sẽ chuyển hướng bạn đến cổng thanh toán an toàn <strong>VNPay Sandbox</strong>.</li>
            <li>Hoàn tất các bước xác thực OTP từ ngân hàng.</li>
            <li>Sau khi giao dịch thành công, số dư ví sẽ được cập nhật tự động lập tức.</li>
        </ul>
    </div>
</div>

<div class="card">
    <h3>Lịch sử giao dịch</h3>
    <% if (transactions == null || transactions.isEmpty()) { %>
    <p class="note">Chưa có giao dịch nào phát sinh.</p>
    <% } else { %>
    <table>
        <thead>
        <tr>
            <th>Mã GD (Ref)</th>
            <th>Số tiền</th>
            <th>Trạng thái</th>
            <th>Thời gian</th>
        </tr>
        </thead>
        <tbody>
        <% for (WalletTransaction txn : transactions) {
            String statusClass = "status-pending";
            String statusText = "Đang xử lý";
            if ("SUCCESS".equalsIgnoreCase(txn.getStatus())) { statusClass = "status-success"; statusText = "Thành công"; }
            else if ("FAILED".equalsIgnoreCase(txn.getStatus())) { statusClass = "status-failed"; statusText = "Thất bại"; }

            boolean transactionSuccess = "SUCCESS".equalsIgnoreCase(txn.getStatus());
            boolean deposit = "DEPOSIT".equalsIgnoreCase(txn.getType());
            boolean packagePurchase = "PACKAGE".equalsIgnoreCase(txn.getType());
            String amountSign = "";
            String amountClass = "amount-neutral";
            if (transactionSuccess && deposit) {
                amountSign = "+";
                amountClass = "amount-credit";
            } else if (transactionSuccess && packagePurchase) {
                amountSign = "-";
                amountClass = "amount-debit";
            }
        %>
        <tr>
            <td style="font-family: monospace;"><%= txn.getVnpTxnRef() %></td>
            <td class="<%= amountClass %>"><%= amountSign %><%= String.format("%,d", txn.getAmount()) %> ₫</td>
            <td><span class="status <%= statusClass %>"><%= statusText %></span></td>
            <td style="color: #6b7280;"><%= txn.getCreatedAt() != null ? txn.getCreatedAt().format(formatter) : "-" %></td>
        </tr>
        <% } %>
        </tbody>
    </table>
    <% } %>
</div>

<script>
    document.querySelectorAll(".quick-btn").forEach(btn => {
        btn.addEventListener("click", () => {
            document.getElementById("amount").value = btn.dataset.amount;
        });
    });
</script>
</body>
</html>
