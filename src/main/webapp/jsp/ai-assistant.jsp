<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, model.ChatHistory" %>
<%
    String feature = (String) request.getAttribute("feature");
    List<ChatHistory> history = (List<ChatHistory>) request.getAttribute("chatHistory");
    String title = "LEARNING_PATH".equals(feature) ? "Tư vấn lộ trình học" : "Trợ lý AI SinoNihon";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AI Assistant</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: #f4f6f8 !important;
            margin: 0 !important;
            padding: 0 !important;
            height: 100vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        .chat-header {
            height: 56px;
            padding: 0 25px !important;
            background: #ffffff !important;
            border: 0 !important;
            border-bottom: 1px solid #e2e8f0 !important;
            border-radius: 0 !important;
            box-shadow: none !important;
            color: #111827;
            font-weight: 600;
            font-size: 18px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .chat-box {
            flex: 1;
            min-height: 0;
            padding: 25px;
            overflow-y: auto;
            background: #f8fafc;
            scroll-behavior: smooth;
        }

        .message {
            margin: 0 0 20px;
            display: flex;
        }

        .message.user { justify-content: flex-end; }

        .message-content {
            max-width: 75%;
            padding: 14px 18px;
            border-radius: 16px;
            line-height: 1.5;
            font-size: 15px;
            white-space: pre-wrap;
            box-shadow: 0 1px 2px rgba(0,0,0,0.05);
            overflow-wrap: anywhere;
        }

        /* User Bubble */
        .user .message-content {
            background: #4338ca;
            color: white;
            border-bottom-right-radius: 4px;
        }

        /* AI Bubble */
        .ai .message-content {
            background: #ffffff;
            color: #1f2937;
            border: 1px solid #e5e7eb;
            border-bottom-left-radius: 4px;
        }

        .chat-input-area {
            flex: 0 0 auto;
            padding: 20px 25px 22px !important;
            background: #ffffff !important;
            border: 0 !important;
            border-top: 1px solid #e2e8f0 !important;
            border-radius: 0 !important;
            box-shadow: none !important;
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .chat-input-inner {
            width: 100%;
            margin: 0;
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .chat-input-area input {
            flex: 1;
            height: 48px;
            padding: 0 20px;
            border: 1px solid #d1d5db;
            border-radius: 8px !important;
            font-size: 15px;
            outline: none;
            transition: border 0.2s;
            font-family: inherit;
        }

        .chat-input-area input:focus { border-color: #4338ca; }

        .chat-input-area button {
            width: 76px;
            height: 48px;
            padding: 0;
            background: #4338ca !important;
            color: white;
            border: none;
            border-radius: 8px !important;
            cursor: pointer;
            font-size: 15px;
            font-weight: 600;
            transition: background 0.2s;
            flex: 0 0 auto;
        }

        .chat-input-area button:hover { background: #3730a3; }
        .chat-input-area button:disabled { background: #9ca3af; cursor: not-allowed; }

        /* Animation Loading AI */
        .loading {
            display: none;
            color: #6b7280;
            font-style: italic;
            margin-bottom: 15px;
            font-size: 14px;
            padding-left: 10px;
        }
        .loading span { animation: blink 1.4s infinite both; font-size: 20px; line-height: 1;}
        .loading span:nth-child(2) { animation-delay: 0.2s; }
        .loading span:nth-child(3) { animation-delay: 0.4s; }
        @keyframes blink { 0% { opacity: 0.2; } 20% { opacity: 1; } 100% { opacity: 0.2; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body class="ai-page">

<div class="chat-header">
    <span>🤖</span> <%= title %>
</div>

<div class="chat-box" id="chatBox">
    <% if(history != null && !history.isEmpty()) {
        for(ChatHistory msg : history) { %>
    <div class="message <%= msg.getSenderType().toLowerCase() %>">
        <div class="message-content"><%= msg.getMessage() %></div>
    </div>
    <%
        }
    } else { %>
    <div class="message ai">
        <div class="message-content">Chào bạn, tôi là Trợ lý AI của SinoNihon. Hãy đặt câu hỏi hoặc gõ "Bắt đầu" để chúng tôi hỗ trợ bạn nhé!</div>
    </div>
    <% } %>

    <div class="loading" id="loadingIndicator">AI đang nhập câu trả lời<span>.</span><span>.</span><span>.</span></div>
</div>

<div class="chat-input-area">
    <div class="chat-input-inner">
        <input type="text" id="userInput" placeholder="Nhập tin nhắn..." onkeypress="handleKeyPress(event)">
        <button id="sendBtn" onclick="sendMessage()">Gửi</button>
    </div>
</div>

<script>
    const chatBox = document.getElementById("chatBox");
    const userInput = document.getElementById("userInput");
    const sendBtn = document.getElementById("sendBtn");
    const loadingIndicator = document.getElementById("loadingIndicator");
    const feature = "<%= feature %>";

    // Tự động cuộn xuống cuối khi load
    chatBox.scrollTop = chatBox.scrollHeight;

    function handleKeyPress(e) {
        if (e.key === 'Enter' && !sendBtn.disabled) {
            sendMessage();
        }
    }

    function createMessageBubble(sender) {
        const msgDiv = document.createElement("div");
        msgDiv.className = "message " + sender;
        const contentDiv = document.createElement("div");
        contentDiv.className = "message-content";
        msgDiv.appendChild(contentDiv);
        chatBox.insertBefore(msgDiv, loadingIndicator);
        return contentDiv;
    }

    function typeWriterEffect(element, text, speed = 15) {
        let i = 0;
        element.textContent = "";

        function typing() {
            if (i < text.length) {
                element.textContent += text.charAt(i);
                i++;
                chatBox.scrollTop = chatBox.scrollHeight;
                setTimeout(typing, speed);
            } else {
                sendBtn.disabled = false;
                userInput.disabled = false;
                userInput.focus();
            }
        }
        typing();
    }

    function sendMessage() {
        const text = userInput.value.trim();
        if (!text) return;

        userInput.disabled = true;
        sendBtn.disabled = true;

        const userContent = createMessageBubble("user");
        userContent.textContent = text;
        userInput.value = "";
        loadingIndicator.style.display = "block";
        chatBox.scrollTop = chatBox.scrollHeight;

        const formData = new URLSearchParams();
        formData.append("message", text);
        formData.append("feature", feature);

        fetch('<%= request.getContextPath() %>/ai-assistant', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
            body: formData.toString()
        })
            .then(response => {
                if (!response.ok) throw new Error("Server error");
                return response.text();
            })
            .then(data => {
                loadingIndicator.style.display = "none";
                const aiContent = createMessageBubble("ai");
                typeWriterEffect(aiContent, data);
            })
            .catch(error => {
                loadingIndicator.style.display = "none";
                const aiContent = createMessageBubble("ai");
                aiContent.textContent = "Xin lỗi, hệ thống đang bận. Vui lòng thử lại sau.";
                sendBtn.disabled = false;
                userInput.disabled = false;
            });
    }
</script>

</body>
</html>
