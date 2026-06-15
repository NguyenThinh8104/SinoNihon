<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.QuestionReview" %>
<%
  Integer score = (Integer) request.getAttribute("score");
  Integer total = (Integer) request.getAttribute("total");
  List<QuestionReview> reviews = (List<QuestionReview>) request.getAttribute("reviews");
  if (score == null) score = 0;
  if (total == null) total = 0;
  double pct = total > 0 ? (score * 100.0 / total) : 0;
  String gradeClass = pct >= 80 ? "excellent" : (pct >= 50 ? "pass" : "fail");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kết quả bài kiểm tra | SinoNihon</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body {
      font-family: 'Inter', sans-serif;
      background: #f3f4f6;
      margin: 0;
      padding: 24px;
      color: #1f2937;
    }
    * { box-sizing: border-box; }

    .page { max-width: 820px; margin: 0 auto; }

    .summary-card {
      background: #fff;
      border-radius: 20px;
      padding: 32px;
      text-align: center;
      border: 1px solid #e5e7eb;
      box-shadow: 0 4px 20px rgba(0,0,0,0.06);
      margin-bottom: 28px;
      border-top: 6px solid #4338ca;
    }
    .summary-card.excellent { border-top-color: #10b981; }
    .summary-card.pass { border-top-color: #f59e0b; }
    .summary-card.fail { border-top-color: #ef4444; }

    .summary-icon { font-size: 48px; margin-bottom: 8px; }
    h1 { margin: 0 0 8px; font-size: 26px; color: #111827; }
    .subtitle { color: #6b7280; font-size: 15px; margin-bottom: 24px; }

    .stats {
      display: flex;
      justify-content: center;
      gap: 20px;
      flex-wrap: wrap;
      margin-bottom: 24px;
    }
    .stat-box {
      background: #f9fafb;
      border: 1px solid #e5e7eb;
      border-radius: 12px;
      padding: 16px 28px;
      min-width: 120px;
    }
    .stat-label { font-size: 12px; color: #6b7280; text-transform: uppercase; letter-spacing: 0.5px; font-weight: 600; }
    .stat-value { font-size: 28px; font-weight: 800; color: #4338ca; margin-top: 4px; }
    .stat-value.green { color: #059669; }
    .stat-value.red { color: #dc2626; }

    .actions { display: flex; gap: 12px; justify-content: center; flex-wrap: wrap; }
    .btn {
      padding: 12px 24px;
      border-radius: 10px;
      font-size: 15px;
      font-weight: 600;
      text-decoration: none;
      border: none;
      cursor: pointer;
      transition: all 0.2s;
    }
    .btn-primary { background: #4338ca; color: #fff; }
    .btn-primary:hover { background: #3730a3; }
    .btn-outline { background: #fff; color: #4338ca; border: 1px solid #c7d2fe; }
    .btn-outline:hover { background: #eef2ff; }

    .review-section h2 {
      font-size: 20px;
      margin: 0 0 16px;
      color: #111827;
      display: flex;
      align-items: center;
      gap: 8px;
    }

    .question-review {
      background: #fff;
      border-radius: 14px;
      padding: 22px;
      margin-bottom: 16px;
      border: 1px solid #e5e7eb;
      border-left: 5px solid #9ca3af;
    }
    .question-review.correct { border-left-color: #10b981; }
    .question-review.wrong { border-left-color: #ef4444; }

    .q-header {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 12px;
      margin-bottom: 14px;
      flex-wrap: wrap;
    }
    .q-num { font-weight: 700; color: #4338ca; font-size: 14px; }
    .q-text { font-size: 16px; font-weight: 600; color: #111827; line-height: 1.5; flex: 1; }

    .badge {
      padding: 5px 12px;
      border-radius: 20px;
      font-size: 12px;
      font-weight: 700;
      white-space: nowrap;
    }
    .badge-correct { background: #d1fae5; color: #065f46; }
    .badge-wrong { background: #fee2e2; color: #991b1b; }

    .answer-rows { display: flex; flex-direction: column; gap: 10px; }
    .answer-row {
      padding: 12px 14px;
      border-radius: 8px;
      font-size: 14px;
      line-height: 1.5;
    }
    .answer-row .label {
      font-weight: 700;
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: 0.4px;
      margin-bottom: 4px;
      display: block;
    }
    .answer-user { background: #fef2f2; border: 1px solid #fecaca; }
    .answer-user.correct-row { background: #ecfdf5; border-color: #a7f3d0; }
    .answer-user .label { color: #b91c1c; }
    .answer-user.correct-row .label { color: #047857; }
    .answer-correct { background: #eff6ff; border: 1px solid #bfdbfe; }
    .answer-correct .label { color: #1d4ed8; }

    .options-list {
      margin-top: 12px;
      padding-top: 12px;
      border-top: 1px dashed #e5e7eb;
      font-size: 13px;
      color: #6b7280;
    }
    .options-list span { display: block; margin-bottom: 4px; }
    .options-list .hl-correct { color: #059669; font-weight: 600; }
    .options-list .hl-wrong { color: #dc2626; font-weight: 600; }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="page">
  <div class="summary-card <%= gradeClass %>">
    <div class="summary-icon"><%= pct >= 80 ? "🎉" : (pct >= 50 ? "📋" : "📚") %></div>
    <h1>Hoàn thành bài kiểm tra</h1>
    <p class="subtitle">Dưới đây là điểm số và chi tiết đáp án từng câu</p>

    <div class="stats">
      <div class="stat-box">
        <div class="stat-label">Điểm</div>
        <div class="stat-value"><%= score %>/<%= total %></div>
      </div>
      <div class="stat-box">
        <div class="stat-label">Tỷ lệ</div>
        <div class="stat-value"><%= String.format("%.0f", pct) %>%</div>
      </div>
      <div class="stat-box">
        <div class="stat-label">Đúng</div>
        <div class="stat-value green"><%= score %></div>
      </div>
      <div class="stat-box">
        <div class="stat-label">Sai</div>
        <div class="stat-value red"><%= total - score %></div>
      </div>
    </div>

    <div class="actions">
      <a href="<%= request.getContextPath() %>/test" class="btn btn-outline">Danh sách đề</a>
      <a href="<%= request.getContextPath() %>/dashboard" target="_parent" class="btn btn-primary">Về trang chủ</a>
    </div>
  </div>

  <% if (reviews != null && !reviews.isEmpty()) { %>
  <div class="review-section">
    <h2>📝 Chi tiết đáp án</h2>

    <% for (QuestionReview r : reviews) { %>
    <div class="question-review <%= r.isCorrect() ? "correct" : "wrong" %>">
      <div class="q-header">
        <div>
          <div class="q-num">Câu <%= r.getQuestionNumber() %></div>
          <div class="q-text"><%= r.getQuestionText() %></div>
        </div>
        <span class="badge <%= r.isCorrect() ? "badge-correct" : "badge-wrong" %>">
          <%= r.isCorrect() ? "✔ Đúng" : "✗ Sai" %>
        </span>
      </div>

      <div class="answer-rows">
        <div class="answer-row answer-user <%= r.isCorrect() ? "correct-row" : "" %>">
          <span class="label">Bạn chọn</span>
          <%= r.getUserAnswerLabel() %>
        </div>
        <% if (!r.isCorrect()) { %>
        <div class="answer-row answer-correct">
          <span class="label">Đáp án đúng</span>
          <%= r.getCorrectAnswerLabel() %>
        </div>
        <% } %>
      </div>

      <div class="options-list">
        <% if (r.getOptionA() != null && !r.getOptionA().isBlank()) { %>
        <span class="<%= "A".equalsIgnoreCase(r.getCorrectOption()) ? "hl-correct" : ("A".equalsIgnoreCase(r.getUserAnswer()) && !r.isCorrect() ? "hl-wrong" : "") %>">
          A. <%= r.getOptionA() %><%= "A".equalsIgnoreCase(r.getCorrectOption()) ? " ✓" : "" %>
        </span>
        <% } %>
        <% if (r.getOptionB() != null && !r.getOptionB().isBlank()) { %>
        <span class="<%= "B".equalsIgnoreCase(r.getCorrectOption()) ? "hl-correct" : ("B".equalsIgnoreCase(r.getUserAnswer()) && !r.isCorrect() ? "hl-wrong" : "") %>">
          B. <%= r.getOptionB() %><%= "B".equalsIgnoreCase(r.getCorrectOption()) ? " ✓" : "" %>
        </span>
        <% } %>
        <% if (r.getOptionC() != null && !r.getOptionC().isBlank()) { %>
        <span class="<%= "C".equalsIgnoreCase(r.getCorrectOption()) ? "hl-correct" : ("C".equalsIgnoreCase(r.getUserAnswer()) && !r.isCorrect() ? "hl-wrong" : "") %>">
          C. <%= r.getOptionC() %><%= "C".equalsIgnoreCase(r.getCorrectOption()) ? " ✓" : "" %>
        </span>
        <% } %>
        <% if (r.getOptionD() != null && !r.getOptionD().isBlank()) { %>
        <span class="<%= "D".equalsIgnoreCase(r.getCorrectOption()) ? "hl-correct" : ("D".equalsIgnoreCase(r.getUserAnswer()) && !r.isCorrect() ? "hl-wrong" : "") %>">
          D. <%= r.getOptionD() %><%= "D".equalsIgnoreCase(r.getCorrectOption()) ? " ✓" : "" %>
        </span>
        <% } %>
      </div>
    </div>
    <% } %>
  </div>

  <div class="actions" style="margin-top: 8px; margin-bottom: 40px;">
    <a href="<%= request.getContextPath() %>/test" class="btn btn-outline">Làm đề khác</a>
    <a href="<%= request.getContextPath() %>/dashboard" target="_parent" class="btn btn-primary">Về trang chủ</a>
  </div>
  <% } %>
</div>

</body>
</html>

