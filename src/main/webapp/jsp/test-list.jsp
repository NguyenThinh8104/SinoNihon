<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.EntranceTest, model.User" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Danh sách đề thi</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }

    .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px; }
    .page-header h2 { margin: 0; font-size: 24px; color: #111827; }

    .test-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 24px; }

    .test-card {
      background: #ffffff; padding: 25px; border-radius: 16px;
      box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); border: 1px solid #e5e7eb;
      border-top: 4px solid #4338ca; transition: all 0.3s ease; display: flex; flex-direction: column;
    }
    .test-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px -5px rgba(67, 56, 202, 0.15); border-color: #c7d2fe; }

    .test-title { font-size: 18px; font-weight: 700; color: #111827; margin-bottom: 8px; line-height: 1.2; }
    .test-code { font-size: 12px; color: #9ca3af; margin-bottom: 10px; }

    .test-meta { font-size: 13px; color: #6b7280; margin-bottom: 25px; flex-grow: 1; line-height: 1.6;}
    .test-meta span { display: block; }

    .source-badge {
      display: inline-block;
      margin-top: 6px;
      padding: 4px 10px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 600;
    }
    .source-word { background: #dbeafe; color: #1d4ed8; }
    .source-ai { background: #ede9fe; color: #6d28d9; }
    .source-other { background: #f3f4f6; color: #4b5563; }

    .take-btn {
      display: block; text-align: center; background: #e0e7ff; color: #4338ca;
      padding: 12px 0; text-decoration: none; border-radius: 8px; font-weight: 600; font-size: 14px;
      transition: all 0.2s;
    }
    .take-btn:hover { background: #4338ca; color: white; }
    .locked-card { opacity: 0.78; border-top-color: #94a3b8; }
    .lock-badge { display:inline-block; margin-left: 6px; padding: 3px 8px; border-radius:999px; background:#fee2e2; color:#b91c1c; font-size:11px; font-weight:700; }
    .locked-btn { display:block; text-align:center; background:#111827; color:#fff; padding:12px 0; text-decoration:none; border-radius:8px; font-weight:700; font-size:14px; }

    .empty-state { grid-column: 1 / -1; text-align: center; color: #6b7280; padding: 40px; background: #f9fafb; border-radius: 12px; border: 1px dashed #d1d5db; }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<%
  String successMsg = (String) request.getSession().getAttribute("success");
  if (successMsg != null) {
%>
<script>alert("✅ <%= successMsg %>");</script>
<%
    request.getSession().removeAttribute("success");
  }
%>

<div class="page-header">
  <h2>📚 Danh sách Bài Kiểm Tra</h2>
</div>
<% if (request.getAttribute("testError") != null) { %>
<div style="background:#fef2f2; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:18px; border-left:4px solid #ef4444;">
  <%= request.getAttribute("testError") %>
</div>
<% } %>

<div class="test-grid">
  <%
    List<EntranceTest> tests = (List<EntranceTest>) request.getAttribute("testList");
    Boolean paidAttr = (Boolean) request.getAttribute("hasPaidAccess");
    boolean hasPaidAccess = Boolean.TRUE.equals(paidAttr);
    if (tests != null && !tests.isEmpty()) {
      int idx = 0;
      for (EntranceTest t : tests) {
        boolean locked = !hasPaidAccess && idx >= 1;
        String title = t.getTitle() != null && !t.getTitle().trim().isEmpty()
                ? t.getTitle().trim()
                : "Bài kiểm tra #" + t.getTestID();
        String rawSource = t.getSource();
        String sourceLabel;
        String sourceClass;
        if (rawSource != null && "Word".equalsIgnoreCase(rawSource.trim())) {
          sourceLabel = "Word";
          sourceClass = "source-word";
        } else if (rawSource != null && (
            "AI Generate".equalsIgnoreCase(rawSource.trim())
            || "Make Tests".equalsIgnoreCase(rawSource.trim())
            || "AI-Gemini".equalsIgnoreCase(rawSource.trim())
            || rawSource.toLowerCase().contains("ai"))) {
          sourceLabel = "AI Generate";
          sourceClass = "source-ai";
        } else {
          sourceLabel = (rawSource != null && !rawSource.isBlank()) ? rawSource : "Không rõ";
          sourceClass = "source-other";
        }
  %>
  <div class="test-card <%= locked ? "locked-card" : "" %>">
    <div class="test-title"><%= title %><% if (locked) { %><span class="lock-badge">Khóa</span><% } %></div>
    <div class="test-code">Mã: <%= t.getTestID() %></div>
    <div class="test-meta">
      <span>🗓 <b>Ngày tạo:</b> <%= t.getCreatedAt() != null ? t.getCreatedAt().toString().substring(0, 16) : "Mới nhất" %></span>
      <span>
        <span class="source-badge <%= sourceClass %>"><%= sourceLabel %></span>
      </span>
    </div>
    <% if (locked) { %>
    <a href="<%= request.getContextPath() %>/service-packages" class="locked-btn" target="_self">Đăng ký gói để mở khóa</a>
    <% } else { %>
    <a href="<%= request.getContextPath() %>/test?action=take&testID=<%= t.getTestID() %>" class="take-btn" target="_self">Bắt đầu làm bài →</a>
    <% } %>
  </div>
  <%      idx++;
      }
  } else {
  %>
  <div class="empty-state">
    Hiện tại chưa có bài kiểm tra nào trên hệ thống.
  </div>
  <% } %>
</div>

</body>
</html>
