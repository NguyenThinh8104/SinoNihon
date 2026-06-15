<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List, model.Question" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Làm bài kiểm tra</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }

    .test-container { max-width: 800px; margin: 0 auto; }
    h2 { text-align: center; color: #111827; border-bottom: 1px solid #e5e7eb; padding-bottom: 20px; margin-top: 0; margin-bottom: 30px; font-size: 24px;}

    .question-card { margin-bottom: 25px; padding: 25px; background: #ffffff; border-radius: 12px; border: 1px solid #e5e7eb; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
    .q-text { font-size: 16px; font-weight: 600; margin-bottom: 20px; color: #111827; line-height: 1.6; }

    .options { display: flex; flex-direction: column; gap: 10px; }
    .options label {
      display: flex; align-items: center; background: #f9fafb; padding: 14px 16px; border-radius: 8px;
      cursor: pointer; border: 1px solid #e5e7eb; transition: all 0.2s ease; font-size: 15px; color: #374151;
    }
    .options label:hover { background: #e0e7ff; border-color: #a5b4fc; color: #4338ca;}

    /* Highlight khi chọn Radio */
    .options input[type="radio"] { margin-right: 12px; width: 18px; height: 18px; accent-color: #4338ca; cursor: pointer; }

    .submit-btn {
      display: block; width: 100%; background: #4338ca; color: white; padding: 16px; border: none; border-radius: 12px;
      font-size: 16px; font-weight: 600; cursor: pointer; margin-top: 35px; transition: background 0.3s ease;
      box-shadow: 0 4px 12px rgba(67, 56, 202, 0.2);
    }
    .submit-btn:hover { background: #3730a3; transform: translateY(-2px); }

    .empty-state { text-align: center; padding: 60px 20px; background: #f9fafb; border-radius: 12px; border: 1px dashed #d1d5db;}
    .empty-state h3 { color: #dc2626; margin-top: 0;}
    .back-link { display: inline-block; margin-top: 15px; padding: 10px 20px; background: #4338ca; color: white; text-decoration: none; border-radius: 8px; font-weight: 500;}
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="test-container">
  <h2>📝 Bắt đầu làm bài</h2>

  <%
    List<Question> questions = (List<Question>) request.getAttribute("questions");
    if (questions != null && !questions.isEmpty()) {
  %>
  <form action="<%= request.getContextPath() %>/test" method="post" onsubmit="return confirmSubmit()">
    <input type="hidden" name="action" value="submit">
    <input type="hidden" name="testID" value="<%= request.getAttribute("testID") %>">

    <% for (int i = 0; i < questions.size(); i++) {
      Question q = questions.get(i);
    %>
    <div class="question-card">
      <div class="q-text">Câu <%= (i+1) %>: <%= q.getQuestionText() %></div>
      <div class="options">
        <% if(q.getOptionA() != null && !q.getOptionA().trim().isEmpty()) { %>
        <label><input type="radio" name="q_<%= q.getQuestionID() %>" value="A" required> A. <%= q.getOptionA() %></label>
        <% } %>
        <% if(q.getOptionB() != null && !q.getOptionB().trim().isEmpty()) { %>
        <label><input type="radio" name="q_<%= q.getQuestionID() %>" value="B" required> B. <%= q.getOptionB() %></label>
        <% } %>
        <% if(q.getOptionC() != null && !q.getOptionC().trim().isEmpty()) { %>
        <label><input type="radio" name="q_<%= q.getQuestionID() %>" value="C" required> C. <%= q.getOptionC() %></label>
        <% } %>
        <% if(q.getOptionD() != null && !q.getOptionD().trim().isEmpty()) { %>
        <label><input type="radio" name="q_<%= q.getQuestionID() %>" value="D" required> D. <%= q.getOptionD() %></label>
        <% } %>
      </div>
    </div>
    <% } %>

    <button type="submit" class="submit-btn">Nộp Bài Ngay</button>
  </form>

  <% } else { %>
  <div class="empty-state">
    <h3>⚠ Không tìm thấy câu hỏi!</h3>
    <p style="color: #6b7280;">Bài kiểm tra này chưa có câu hỏi hoặc đang được bảo trì.</p>
    <a href="<%= request.getContextPath() %>/dashboard" target="_parent" class="back-link">Quay lại Dashboard</a>
  </div>
  <% } %>

</div>

<script>
  function confirmSubmit() {
    return confirm("Bạn có chắc chắn muốn nộp bài? Không thể thay đổi đáp án sau khi nộp.");
  }
</script>

</body>
</html>
