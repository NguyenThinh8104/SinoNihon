<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.ListeningAudio" %>
<%
    ListeningAudio audio = (ListeningAudio) request.getAttribute("audio");
    boolean hasAnswer = audio.getExpectedText() != null && !audio.getExpectedText().trim().isEmpty();
    String audioSrc = audio.getFilePath() != null
            && (audio.getFilePath().startsWith("http://") || audio.getFilePath().startsWith("https://"))
            ? audio.getFilePath()
            : request.getContextPath() + "/" + audio.getFilePath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Luyện nghe: <%= audio.getTitle() %></title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; margin: 0; padding: 24px; background: #ffffff; color: #1f2937; }
        * { box-sizing: border-box; }

        .page { max-width: 1000px; margin: 0 auto; display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
        @media (max-width: 860px) { .page { grid-template-columns: 1fr; } }

        .card { background: #ffffff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 25px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }

        h2 { margin-top: 0; font-size: 22px; color: #111827; margin-bottom: 15px;}
        h3 { margin-top: 0; font-size: 18px; color: #111827; margin-bottom: 20px; border-bottom: 1px solid #f3f4f6; padding-bottom: 10px;}

        .tag { display: inline-block; background: #e0e7ff; color: #4338ca; border-radius: 20px; padding: 4px 12px; font-size: 12px; font-weight: 600; margin-bottom: 15px; }

        audio { width: 100%; margin: 15px 0 25px 0; border-radius: 8px; outline: none;}

        textarea {
            width: 100%; min-height: 200px; padding: 15px; border: 1px solid #d1d5db;
            border-radius: 12px; font-size: 15px; resize: vertical; font-family: inherit; line-height: 1.6;
            transition: all 0.2s; background: #f9fafb;
        }
        textarea:focus { outline: none; border-color: #4338ca; background: #fff; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }

        .btn {
            display: inline-block; border: none; border-radius: 10px; padding: 14px 20px;
            font-size: 15px; font-weight: 600; cursor: pointer; text-decoration: none; transition: all 0.2s; text-align: center;
        }
        .btn-primary { background: #4338ca; color: #fff; width: 100%; margin-top: 15px;}
        .btn-primary:hover { background: #3730a3; }

        .btn-secondary { background: #f3f4f6; color: #4b5563; }
        .btn-secondary:hover { background: #e5e7eb; color: #111827;}

        .feedback { margin-top: 20px; padding: 15px; border-radius: 10px; font-size: 14px; display: none; font-weight: 500;}
        .feedback.success { display: block; background: #d1fae5; color: #065f46; border: 1px solid #a7f3d0; }
        .feedback.error { display: block; background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }

        .hint { color: #6b7280; font-size: 14px; line-height: 1.6; background: #f9fafb; padding: 12px; border-radius: 8px; border-left: 4px solid #d1d5db;}
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="page">
    <div class="card">
        <span class="tag"><%= audio.getLanguage() %></span>
        <h2><%= audio.getTitle() %></h2>
        <p class="hint" style="border-left-color: #4338ca;">🎧 Nghe file âm thanh và gõ lại nội dung bạn nghe được. Bạn có thể tua lại nhiều lần.</p>

        <audio controls src="<%=audioSrc%>"></audio>

        <a class="btn btn-secondary" href="<%=request.getContextPath()%>/listening-test">← Quay lại danh sách</a>
    </div>

    <div class="card">
        <h3>📝 Nhập đáp án của bạn</h3>
        <textarea id="userAnswer" placeholder="Bắt đầu gõ nội dung vào đây..."></textarea>

        <% if (hasAnswer) { %>
        <button class="btn btn-primary" type="button" onclick="checkAnswer()">Kiểm tra kết quả</button>
        <input type="hidden" id="expectedText" value="<%= audio.getExpectedText().replace("\"", "&quot;") %>">
        <div id="feedback" class="feedback"></div>
        <% } else { %>
        <p class="hint" style="margin-top: 20px; border-left-color: #f59e0b;">⚠ Bài nghe này chưa có đáp án chuẩn từ hệ thống. Hãy tự luyện nghe và nhờ Mentor chấm điểm nhé.</p>
        <% } %>
    </div>
</div>

<% if (hasAnswer) { %>
<script>
    function normalizeText(text) {
        // Loại bỏ khoảng trắng thừa và các dấu câu thông dụng
        return text.trim().toLowerCase().replace(/[.,!?，。！？\s]+/g, " ");
    }

    function checkAnswer() {
        const expectedText = document.getElementById("expectedText").value;
        const userAnswer = document.getElementById("userAnswer").value;
        const feedback = document.getElementById("feedback");

        const normalizedUser = normalizeText(userAnswer);
        const normalizedExpected = normalizeText(expectedText);

        feedback.className = "feedback";
        if (!normalizedUser || normalizedUser === " ") {
            feedback.className = "feedback error";
            feedback.textContent = "⚠ Vui lòng nhập nội dung bạn nghe được trước khi kiểm tra.";
            return;
        }

        if (normalizedUser === normalizedExpected) {
            feedback.className = "feedback success";
            feedback.textContent = "✔ Tuyệt vời! Bạn đã nghe và chép đúng hoàn toàn.";
        } else {
            feedback.className = "feedback error";
            feedback.textContent = "❌ Chưa khớp hoàn toàn. Hãy nghe lại đoạn bị sai và thử sửa lại nhé.";
        }
    }
</script>
<% } %>
</body>
</html>
