<%@page contentType="text/html;charset=UTF-8" %>
<%@page import="java.util.*,model.PostComment,model.Comment" %>

<!DOCTYPE html>
<html>
<head>
    <title>Cộng đồng</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background: #f3f4f6; margin: 0; padding: 24px; color: #1f2937;}
        * { box-sizing: border-box; }

        .container { max-width: 700px; margin: auto; }

        /* Tabs */
        .group-tabs { display: flex; gap: 10px; margin-bottom: 25px; overflow-x: auto; padding-bottom: 5px;}
        .group-tab {
            text-decoration: none; padding: 10px 20px; border-radius: 20px;
            background: #ffffff; color: #4b5563; font-size: 14px; font-weight: 600;
            border: 1px solid #e5e7eb; transition: all 0.2s; white-space: nowrap;
        }
        .group-tab:hover { background: #f9fafb; border-color: #d1d5db; }
        .group-tab.active { background: #4338ca; color: white; border-color: #4338ca; }

        /* Post Box */
        .post-box { background: white; padding: 20px; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); margin-bottom: 30px; border: 1px solid #e5e7eb;}
        .post-box textarea {
            width: 100%; height: 80px; padding: 15px; border: 1px solid #e5e7eb; border-radius: 10px;
            resize: none; font-family: inherit; font-size: 15px; background: #f9fafb;
        }
        .post-box textarea:focus { outline: none; border-color: #4338ca; background: #fff; }

        .btn { padding: 10px 20px; border: none; border-radius: 8px; cursor: pointer; font-weight: 600; font-size: 14px; transition: 0.2s; }
        .btn-post { background: #4338ca; color: white; margin-top: 15px; width: 100%; }
        .btn-post:hover { background: #3730a3; }

        /* Post Card */
        .post-card { background: white; padding: 20px; margin-bottom: 20px; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #e5e7eb;}
        .post-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
        .post-user { font-weight: 600; color: #4338ca; font-size: 16px; display: flex; align-items: center; gap: 8px; }
        .post-time { font-size: 12px; color: #6b7280; }
        .post-content { font-size: 15px; line-height: 1.6; margin-bottom: 15px; white-space: pre-line; }

        /* Actions */
        .post-actions { display: flex; align-items: center; gap: 20px; border-top: 1px solid #f3f4f6; border-bottom: 1px solid #f3f4f6; padding: 10px 0; margin-bottom: 15px; }
        .action-item { display: flex; align-items: center; gap: 6px; cursor: pointer; color: #6b7280; font-weight: 500; font-size: 14px; user-select: none; }
        .heart.liked { color: #ef4444; }

        /* Comments */
        .comment-box { display: none; margin-bottom: 15px; display: flex; gap: 10px;}
        .comment-box input, .reply-box input { flex: 1; padding: 10px 15px; border-radius: 20px; border: 1px solid #e5e7eb; font-size: 14px; outline: none; }
        .comment-box input:focus, .reply-box input:focus { border-color: #4338ca; }
        .comment-btn { background: #4338ca; color: white; border-radius: 20px; padding: 8px 16px; }

        .comment-item { background: #f9fafb; padding: 12px 15px; border-radius: 12px; margin-bottom: 10px; font-size: 14px; line-height: 1.5; }
        .reply-comment { margin-left: 30px; background: #ffffff; border: 1px solid #f3f4f6; }
        .comment-meta { display: flex; gap: 15px; margin-top: 5px; font-size: 12px; color: #6b7280; font-weight: 500;}
        .reply-btn, .comment-like { cursor: pointer; }
        .reply-btn:hover { color: #4338ca; }
        .comment-like.liked { color: #ef4444; }

        .reply-box { display: none; margin-top: 10px; display: flex; gap: 10px; margin-left: 30px; }
        .view-more { color: #4338ca; cursor: pointer; font-size: 13px; font-weight: 600; text-align: center; display: block; margin-top: 10px; }

        /* Modal */
        .modal { display: none; position: fixed; left: 0; top: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; backdrop-filter: blur(4px); }
        .modal-box { background: white; width: 90%; max-width: 600px; margin: 40px auto; border-radius: 16px; padding: 25px; max-height: 85vh; display: flex; flex-direction: column;}
        .modal-header { display: flex; justify-content: space-between; font-weight: bold; margin-bottom: 15px; font-size: 18px; border-bottom: 1px solid #e5e7eb; padding-bottom: 10px;}
        .close-btn { cursor: pointer; color: #6b7280; }
        .modal-comments { overflow-y: auto; margin-top: 15px; flex: 1; padding-right: 5px;}

        /* Chat System */
        .chat-button { position: fixed; bottom: 30px; right: 30px; background: #4338ca; color: white; border: none; border-radius: 50%; width: 60px; height: 60px; font-size: 24px; cursor: pointer; box-shadow: 0 4px 12px rgba(67, 56, 202, 0.3); transition: transform 0.2s; z-index: 900;}
        .chat-button:hover { transform: scale(1.05); }

        .chat-history { position: fixed; bottom: 100px; right: 30px; width: 280px; background: white; border-radius: 12px; box-shadow: 0 10px 25px rgba(0, 0, 0, 0.15); display: none; max-height: 350px; overflow-y: auto; z-index: 900; border: 1px solid #e5e7eb;}
        .chat-user { padding: 15px; border-bottom: 1px solid #f3f4f6; cursor: pointer; display: flex; align-items: center; gap: 10px; font-weight: 500; font-size: 14px;}
        .chat-user::before { content: '👤'; background: #e0e7ff; width: 32px; height: 32px; display: flex; align-items: center; justify-content: center; border-radius: 50%; }
        .chat-user:hover { background: #f9fafb; }

        .chat-window { position: fixed; bottom: 0; right: 330px; width: 320px; height: 420px; background: white; border-radius: 12px 12px 0 0; box-shadow: 0 5px 25px rgba(0, 0, 0, 0.15); display: none; flex-direction: column; z-index: 900; border: 1px solid #e5e7eb;}
        .chat-header { background: #4338ca; color: white; padding: 15px; font-weight: 600; display: flex; justify-content: space-between; border-radius: 12px 12px 0 0; }

        .chat-messages { flex: 1; padding: 15px; overflow-y: auto; display: flex; flex-direction: column; background: #f9fafb;}
        .msg { max-width: 75%; padding: 10px 14px; border-radius: 16px; margin: 4px 0; word-wrap: break-word; font-size: 14px; line-height: 1.4;}
        .msg.me { background: #4338ca; color: white; align-self: flex-end; border-bottom-right-radius: 4px; }
        .msg.other { background: #ffffff; border: 1px solid #e5e7eb; align-self: flex-start; border-bottom-left-radius: 4px; }

        .chat-input { border-top: 1px solid #e5e7eb; padding: 12px; display: flex; gap: 8px; background: white;}
        .chat-input input { flex: 1; padding: 10px; border-radius: 20px; border: 1px solid #e5e7eb; outline: none; font-size: 14px;}
        .chat-input input:focus { border-color: #4338ca; }
        .chat-input button { background: none; border: none; color: #4338ca; font-weight: bold; cursor: pointer; padding: 0 10px;}
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>

<body>

<div class="container">
    <% Integer gid = (Integer) request.getAttribute("groupID"); %>

    <div class="group-tabs">
        <a class="group-tab <%= gid==null ? "active" : "" %>" href="<%=request.getContextPath()%>/community">🌍 Bảng chung</a>
        <a class="group-tab <%= (gid!=null && gid==1) ? "active" : "" %>" href="<%=request.getContextPath()%>/community?group=1">🎓 Du học</a>
        <a class="group-tab <%= (gid!=null && gid==2) ? "active" : "" %>" href="<%=request.getContextPath()%>/community?group=2">💼 Công việc</a>
    </div>

    <div class="post-box">
        <% Integer currentGroup = (Integer) request.getAttribute("groupID"); %>
        <form action="<%=request.getContextPath()%>/community" method="post">
            <input type="hidden" name="action" value="post">
            <% if(currentGroup != null){ %> <input type="hidden" name="groupID" value="<%=currentGroup%>"> <% } %>
            <textarea name="content" placeholder="Chia sẻ kiến thức hoặc đặt câu hỏi..."></textarea>
            <button class="btn btn-post">Đăng bài</button>
        </form>
    </div>

    <%
        List<PostComment> posts = (List<PostComment>) request.getAttribute("posts");
        Map<Integer, List<Comment>> commentMap = (Map<Integer, List<Comment>>) request.getAttribute("commentMap");
        if (posts != null) {
            for (PostComment p : posts) {
                List<Comment> comments = commentMap.get(p.getPostID());
    %>

    <div class="post-card" id="post-<%=p.getPostID()%>" data-user="<%=p.getUsername()%>" data-content="<%=p.getContent()%>" data-likes="<%=p.getLikeCount()%>"
         data-comments='
<%
if(comments!=null){
for(Comment c:comments){
if(c.getParentCommentID()==null){
%>
<div class="comment-item">
    <b><%=c.getUsername()%></b>: <%=c.getContent()%>
    <div class="comment-meta">
        <span class="comment-like" onclick="likeComment(<%=c.getCommentID()%>)" id="comment-heart-<%=c.getCommentID()%>">♡ Thích (<span id="comment-like-count-<%=c.getCommentID()%>"><%= new dao.CommunityDAO().countCommentLike(c.getCommentID()) %></span>)</span>
        <span class="reply-btn" onclick="toggleReply(<%=c.getCommentID()%>)">Phản hồi</span>
    </div>
    <form id="like-comment-form-<%=c.getCommentID()%>" action="<%=request.getContextPath()%>/community" method="post" style="display:none">
        <input type="hidden" name="action" value="likeComment">
        <input type="hidden" name="commentID" value="<%=c.getCommentID()%>">
        <input type="hidden" name="groupID" value="<%=gid%>">
    </form>
    <div class="reply-box" id="reply-box-<%=c.getCommentID()%>">
        <form action="<%=request.getContextPath()%>/community" method="post" style="display:flex; width:100%; gap:10px;">
            <input type="hidden" name="action" value="reply">
            <input type="hidden" name="postID" value="<%=p.getPostID()%>">
            <input type="hidden" name="parentCommentID" value="<%=c.getCommentID()%>">
            <input type="hidden" name="groupID" value="<%=gid%>">
            <input name="content" placeholder="Viết phản hồi...">
            <button class="btn comment-btn">Gửi</button>
        </form>
    </div>
</div>
<%
for(Comment r:comments){
if(r.getParentCommentID()!=null && r.getParentCommentID()==c.getCommentID()){
%>
<div class="comment-item reply-comment"><b><%=r.getUsername()%></b>: <%=r.getContent()%></div>
<% } } } } } %>'>

        <div class="post-header">
            <div class="post-user" style="cursor:pointer" onclick="openChat('<%=p.getUsername()%>',<%=p.getUserID()%>)">
                <div style="background:#e0e7ff; border-radius:50%; width:36px; height:36px; display:flex; align-items:center; justify-content:center; font-size:16px;">👤</div>
                <%=p.getUsername()%>
            </div>
            <div class="post-time"><%=p.getCreatedAt()%></div>
        </div>

        <div class="post-content"><%=p.getContent()%></div>

        <div class="post-actions">
            <div class="action-item heart" onclick="likePost(<%=p.getPostID()%>)" id="heart-<%=p.getPostID()%>">♡ <%=p.getLikeCount()%> Thích</div>
            <% int commentCount = (comments == null) ? 0 : comments.size(); %>
            <div class="action-item" onclick="toggleComment(<%=p.getPostID()%>)">💬 <%=commentCount%> Bình luận</div>
            <form id="like-form-<%=p.getPostID()%>" action="<%=request.getContextPath()%>/community" method="post" style="display:none">
                <input type="hidden" name="action" value="like">
                <input type="hidden" name="postID" value="<%=p.getPostID()%>">
                <input type="hidden" name="groupID" value="<%=gid%>">
            </form>
        </div>

        <div class="comment-box" id="comment-box-<%=p.getPostID()%>" style="display:none;">
            <form action="<%=request.getContextPath()%>/community" method="post" style="display:flex; width:100%; gap:10px;">
                <input type="hidden" name="action" value="comment">
                <input type="hidden" name="postID" value="<%=p.getPostID()%>">
                <input type="hidden" name="groupID" value="<%=gid%>">
                <input name="content" placeholder="Viết bình luận...">
                <button class="btn comment-btn">Gửi</button>
            </form>
        </div>

        <div class="comment-list">
            <%
                if (comments != null) {
                    int count = 0;
                    for (Comment c : comments) {
                        if(c.getParentCommentID() == null) {
                            count++;
                            if (count <= 2) {
            %>
            <div class="comment-item">
                <b><%=c.getUsername()%></b>: <%=c.getContent()%>
                <div class="comment-meta">
                    <span class="comment-like" onclick="likeComment(<%=c.getCommentID()%>)">❤️ Thích</span>
                    <span class="reply-btn" onclick="toggleReply(<%=c.getCommentID()%>)">Phản hồi</span>
                </div>
                <div class="reply-box" id="reply-box-<%=c.getCommentID()%>">
                    <form action="<%=request.getContextPath()%>/community" method="post" style="display:flex; width:100%; gap:10px;">
                        <input type="hidden" name="action" value="reply">
                        <input type="hidden" name="postID" value="<%=p.getPostID()%>">
                        <input type="hidden" name="parentCommentID" value="<%=c.getCommentID()%>">
                        <input name="content" placeholder="Viết phản hồi...">
                        <button class="btn comment-btn">Gửi</button>
                    </form>
                </div>
            </div>
            <%
                        }
                    }
                }
                if (count > 2) {
            %>
            <div class="view-more" onclick="openModal(<%=p.getPostID()%>)">Xem tất cả bình luận</div>
            <%
                    }
                }
            %>
        </div>
    </div>
    <%
            }
        }
    %>
</div>

<div class="modal" id="postModal">
    <div class="modal-box">
        <div class="modal-header">
            <span id="modal-user"></span>
            <span class="close-btn" onclick="closeModal()">✕</span>
        </div>
        <div id="modal-content" style="font-size:15px; margin-bottom:15px; white-space:pre-line;"></div>
        <div id="modal-likes" style="color:#6b7280; font-size:13px; margin-bottom:10px; border-bottom:1px solid #e5e7eb; padding-bottom:10px;"></div>
        <div class="modal-comments" id="modal-comments"></div>
    </div>
</div>

<script>
    // LẤY ID CỦA USER ĐANG ĐĂNG NHẬP MỘT CÁCH AN TOÀN TRÁNH SẬP JAVASCRIPT
    <%
        model.User loggedInUser = (model.User) session.getAttribute("user");
        int myUserId = (loggedInUser != null) ? loggedInUser.getUserId() : -1;
    %>
    const MY_USER_ID = <%= myUserId %>;

    function likePost(id) {
        let heart = document.getElementById("heart-" + id)
        heart.classList.toggle("liked")
        if (heart.innerHTML.includes("♡")) { heart.innerHTML = heart.innerHTML.replace("♡", "❤️"); }
        else { heart.innerHTML = heart.innerHTML.replace("❤️", "♡"); }
        document.getElementById("like-form-" + id).submit()
    }

    function toggleComment(id) {
        let box = document.getElementById("comment-box-" + id)
        if (box.style.display === "none" || box.style.display === "") { box.style.display = "flex" }
        else { box.style.display = "none" }
    }

    function toggleReply(id) {
        let box = document.getElementById("reply-box-" + id)
        if (box.style.display === "none" || box.style.display === "") { box.style.display = "flex" }
        else { box.style.display = "none" }
    }

    function likeComment(id) {
        let heart = document.getElementById("comment-heart-" + id)
        heart.classList.toggle("liked")
        if (heart.innerHTML.includes("♡")) { heart.innerHTML = heart.innerHTML.replace("♡", "❤️"); }
        else { heart.innerHTML = heart.innerHTML.replace("❤️", "♡"); }
        document.getElementById("like-comment-form-" + id).submit()
    }

    function openModal(id) {
        let post = document.getElementById("post-" + id)
        document.getElementById("modal-user").innerText = "Bài viết của " + post.dataset.user
        document.getElementById("modal-content").innerHTML = post.dataset.content
        document.getElementById("modal-likes").innerHTML = "❤️ " + post.dataset.likes + " người thích"
        document.getElementById("modal-comments").innerHTML = post.dataset.comments
        document.getElementById("postModal").style.display = "block"
    }

    function closeModal() { document.getElementById("postModal").style.display = "none" }

    function toggleChatHistory() {
        let box = document.getElementById("chatHistory")
        if (box.style.display === "none" || box.style.display === "") {
            box.style.display = "block"; loadChatHistory();
        } else { box.style.display = "none" }
    }

    function loadChatHistory() {
        let list = [];
        try {
            list = JSON.parse(localStorage.getItem("chat_users")) || [];
        } catch (e) {
            list = [];
        }

        let box = document.getElementById("chatHistory");
        box.innerHTML = "";

        // Hiển thị thông báo khi lịch sử chat trống rỗng
        if (list.length === 0) {
            box.innerHTML = `
                <div style="padding: 30px 20px; text-align: center; color: #6b7280; font-size: 14px;">
                    <div style="font-size: 40px; margin-bottom: 12px;">📭</div>
                    <b style="color: #111827;">Hộp thư trống!</b><br><br>
                    <span style="font-size: 13px;">Bạn chưa trò chuyện với ai. Hãy nhấn vào tên một người dùng trên bảng tin để bắt đầu gửi tin nhắn nhé!</span>
                </div>`;
            return;
        }

        list.forEach(function (u) {
            let div = document.createElement("div");
            div.className = "chat-user";
            div.innerText = u.username;
            div.onclick = function () { openChat(u.username, u.id) }
            box.appendChild(div);
        });
    }

    let currentReceiverID = null
    function openChat(username, userID) {
        currentReceiverID = userID
        document.getElementById("chatWindow").style.display = "flex"
        document.getElementById("chatUsername").innerText = username

        let list = JSON.parse(localStorage.getItem("chat_users")) || []
        if(!list.find(u => u.id === userID)){
            list.push({id: userID, username: username})
            localStorage.setItem("chat_users", JSON.stringify(list))
        }
        loadMessages()
    }

    function sendMessage() {
        let msg = document.getElementById("chatInput").value
        if(!msg.trim()) return;

        fetch("<%=request.getContextPath()%>/message", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded" },
            body: "receiverID=" + currentReceiverID + "&message=" + encodeURIComponent(msg)
        }).then(() => {
            document.getElementById("chatInput").value = ""
            loadMessages()
        })
    }

    function loadMessages() {
        if (currentReceiverID == null) return
        fetch("<%=request.getContextPath()%>/message?receiverID=" + currentReceiverID)
            .then(res => res.json())
            .then(data => {
                let box = document.getElementById("chatMessages")
                box.innerHTML = ""
                data.forEach(m => {
                    let div = document.createElement("div")
                    // ĐÃ FIX LỖI CRASH Ở DÒNG NÀY (DÙNG BIẾN MY_USER_ID)
                    if (m.senderID === MY_USER_ID) { div.className = "msg me" }
                    else { div.className = "msg other" }
                    div.innerText = m.text
                    box.appendChild(div)
                })
                box.scrollTop = box.scrollHeight
            })
    }

    setInterval(loadMessages, 2000)

    function closeChat() { document.getElementById("chatWindow").style.display = "none" }
</script>

<button class="chat-button" onclick="toggleChatHistory()">💬</button>
<div class="chat-history" id="chatHistory"></div>
<div class="chat-window" id="chatWindow">
    <div class="chat-header">
        <span id="chatUsername"></span>
        <span style="float:right;cursor:pointer" onclick="closeChat()">✕</span>
    </div>
    <div class="chat-messages" id="chatMessages"></div>
    <div class="chat-input">
        <input id="chatInput" placeholder="Nhập tin nhắn..." onkeypress="if(event.key === 'Enter') sendMessage()">
        <button onclick="sendMessage()">Gửi</button>
    </div>
</div>
</body>
</html>
