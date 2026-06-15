<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Tạo bài thi | SinoNihon</title>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'DM Sans', system-ui, sans-serif; background: #f8fafc; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }
    .header-title { color: #111827; border-bottom: 2px solid #e5e7eb; padding-bottom: 15px; margin: 0 0 24px; font-size: 24px; }
    .grid-layout { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
    @media (max-width: 768px) { .grid-layout { grid-template-columns: 1fr; } }
    .card { background: #fff; padding: 28px; border-radius: 16px; border: 1px solid #e5e7eb; box-shadow: 0 4px 12px rgba(0,0,0,0.04); }
    .card-word { border-top: 4px solid #4338ca; }
    .card-ai { border-top: 4px solid #7c3aed; }
    .card h3 { margin: 0 0 8px; font-size: 18px; }
    .form-group { margin-bottom: 18px; }
    label { display: block; font-weight: 600; margin-bottom: 6px; font-size: 14px; color: #374151; }
    select, input[type="text"], input[type="number"] {
      width: 100%; padding: 11px 14px; border: 1px solid #d1d5db; border-radius: 8px;
      font-family: inherit; font-size: 14px; background: #fff;
    }
    input[type="file"] { width: 100%; padding: 20px; border: 2px dashed #cbd5e1; border-radius: 12px; background: #f8fafc; }
    .btn { width: 100%; padding: 13px; border: none; border-radius: 8px; font-size: 15px; font-weight: 600; color: #fff; cursor: pointer; }
    .btn:disabled { opacity: 0.55; cursor: not-allowed; }
    .btn-upload { background: #4338ca; }
    .btn-ai { background: #7c3aed; }
    .msg { padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; }
    .msg-error { background: #fef2f2; color: #b91c1c; border-left: 4px solid #ef4444; }
    .msg-success { background: #ecfdf5; color: #065f46; border-left: 4px solid #10b981; }
    .msg-info { background: #eff6ff; color: #1e40af; border-left: 4px solid #3b82f6; }
    .hint { font-size: 13px; color: #6b7280; line-height: 1.5; margin: 0 0 16px; }
    .code-hint { background: #f1f5f9; padding: 10px; border-radius: 6px; font-family: monospace; font-size: 12px; margin-top: 8px; color: #334155; border: 1px solid #e2e8f0; }
    #ai-status { margin-top: 14px; min-height: 24px; }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<h2 class="header-title">Quản lý &amp; tạo đề thi</h2>

<% if (request.getAttribute("error") != null) { %>
  <div class="msg msg-error"><%= request.getAttribute("error") %></div>
<% } %>

<div class="grid-layout">
  <div class="card card-word">
    <h3>Tải lên từ Word</h3>
    <p class="hint">Upload file .docx — hệ thống tự bóc tách câu hỏi và đáp án.</p>
    <form action="<%= request.getContextPath() %>/test" method="post" enctype="multipart/form-data">
      <input type="hidden" name="action" value="upload">
      <div class="form-group">
        <label>Tiêu đề đề thi</label>
        <input type="text" name="testTitle" placeholder="VD: Kiểm tra N5 - Từ vựng bài 1" required>
      </div>
      <div class="form-group">
        <label>File đề thi (.docx)</label>
        <input type="file" name="file" accept=".docx" required>
        <div class="code-hint">
          Câu 1: Nội dung...<br>
          A. ... B. ... C. ... D. ...<br>
          Answer: A
        </div>
      </div>
      <button type="submit" class="btn btn-upload">Tải lên &amp; xử lý</button>
    </form>
  </div>

  <div class="card card-ai">
    <h3>Sinh đề bằng AI</h3>
    <p class="hint">Tạo câu hỏi trắc nghiệm tiếng Nhật / Trung theo cấp độ và chủ đề bạn chọn.</p>

    <form id="ai-form" action="<%= request.getContextPath() %>/test" method="post">
      <div class="form-group">
        <label>Ngôn ngữ</label>
        <select name="language" id="ai-language" required>
          <option value="jp">Tiếng Nhật</option>
          <option value="cn">Tiếng Trung</option>
        </select>
      </div>
      <div class="form-group">
        <label>Cấp độ</label>
        <input type="text" id="ai-level" name="level" placeholder="VD: N5, HSK 1..." required>
      </div>
      <div class="form-group">
        <label>Chủ đề (tùy chọn)</label>
        <input type="text" id="ai-topic" name="topic" placeholder="Gia đình, thời gian...">
      </div>
      <div class="form-group">
        <label>Số câu (1–50)</label>
        <input type="number" id="ai-numQuestions" name="numQuestions" value="10" min="1" max="50" required>
      </div>
      <button type="submit" id="ai-submit" class="btn btn-ai">Tạo đề bằng AI</button>
    </form>
    <div id="ai-status"></div>
  </div>
</div>

<script>
(function () {
  var ctx = '<%= request.getContextPath() %>';
  var testUrl = ctx + '/test';
  var form = document.getElementById('ai-form');
  var btn = document.getElementById('ai-submit');
  var statusEl = document.getElementById('ai-status');

  function showStatus(html, className) {
    statusEl.innerHTML = '<div class="msg ' + (className || 'msg-info') + '">' + html + '</div>';
  }

  function parseJsonResponse(res, rawText) {
    var ct = (res.headers.get('Content-Type') || '').toLowerCase();
    if (ct.indexOf('application/json') === -1 && rawText.trim().charAt(0) !== '{') {
      throw new Error('Server trả về HTML thay vì JSON (có thể hết phiên đăng nhập hoặc lỗi servlet). Hãy đăng nhập lại.');
    }
    try {
      return JSON.parse(rawText.trim());
    } catch (e) {
      throw new Error('Không đọc được JSON: ' + e.message);
    }
  }

  form.addEventListener('submit', function (e) {
    e.preventDefault();
    btn.disabled = true;
    showStatus('Đang gửi yêu cầu tới server...', 'msg-info');

    var params = new URLSearchParams();
    params.append('action', 'generateAI');
    params.append('async', 'true');
    params.append('language', document.getElementById('ai-language').value);
    params.append('level', document.getElementById('ai-level').value);
    params.append('topic', document.getElementById('ai-topic').value);
    params.append('numQuestions', document.getElementById('ai-numQuestions').value);

    fetch(testUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
      body: params.toString(),
      credentials: 'same-origin'
    })
    .then(function (res) {
      return res.text().then(function (text) {
        if (!res.ok) throw new Error('HTTP ' + res.status);
        return parseJsonResponse(res, text);
      });
    })
    .then(function (data) {
      if (!data.taskId) {
        throw new Error(data.error || data.message || 'Không nhận được mã tác vụ.');
      }
      pollTask(data.taskId);
    })
    .catch(function (err) {
      showStatus(err.message, 'msg-error');
      btn.disabled = false;
    });
  });

  function pollTask(taskId) {
    var attempts = 0;
    var maxAttempts = 90;
    var pollUrl = testUrl + '?action=taskStatus&taskId=' + encodeURIComponent(taskId);

    showStatus('AI đang sinh đề... (có thể mất 1–2 phút)', 'msg-info');

    var timer = setInterval(function () {
      attempts++;

      fetch(pollUrl, { method: 'GET', credentials: 'same-origin', cache: 'no-store' })
        .then(function (res) {
          return res.text().then(function (text) {
            if (!res.ok) throw new Error('HTTP ' + res.status);
            return parseJsonResponse(res, text);
          });
        })
        .then(function (j) {
          if (j.status === 'done') {
            clearInterval(timer);
            showStatus('Sinh đề thành công! Đang chuyển về danh sách...', 'msg-success');
            setTimeout(function () {
              window.location.href = testUrl;
            }, 800);
            return;
          }
          if (j.status === 'failed') {
            clearInterval(timer);
            showStatus('Lỗi: ' + (j.message || 'AI không tạo được đề.'), 'msg-error');
            btn.disabled = false;
            return;
          }
          if (j.status === 'not_found') {
            clearInterval(timer);
            showStatus('Tác vụ không tồn tại hoặc đã hết hạn. Thử tạo lại.', 'msg-error');
            btn.disabled = false;
            return;
          }
          if (attempts >= maxAttempts) {
            clearInterval(timer);
            showStatus('Quá thời gian chờ (3 phút). Vui lòng thử lại.', 'msg-error');
            btn.disabled = false;
            return;
          }
          showStatus('Đang xử lý... (' + attempts + '/' + maxAttempts + ')', 'msg-info');
        })
        .catch(function (err) {
          clearInterval(timer);
          showStatus(err.message, 'msg-error');
          btn.disabled = false;
        });
    }, 2000);
  }
})();
</script>

</body>
</html>

