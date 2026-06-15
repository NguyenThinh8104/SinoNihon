<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thêm bài Dictation</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Inter', sans-serif; background: #f8fafc; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }
    h2 { margin: 0 0 8px; font-size: 22px; }
    .sub { color: #6b7280; font-size: 14px; margin-bottom: 24px; }
    .card { background: #fff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 28px; max-width: 900px; box-shadow: 0 4px 12px rgba(0,0,0,0.04); }
    .msg { padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; }
    .msg-error { background: #fef2f2; color: #b91c1c; border-left: 4px solid #ef4444; }
    label { display: block; font-weight: 600; margin-bottom: 6px; font-size: 14px; }
    input, select, textarea {
      width: 100%; padding: 10px 14px; border: 1px solid #d1d5db; border-radius: 8px;
      font-family: inherit; font-size: 14px; margin-bottom: 16px;
    }
    .segment-block {
      background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 12px;
      padding: 16px; margin-bottom: 12px; position: relative;
    }
    .segment-block h4 { margin: 0 0 12px; font-size: 14px; color: #4338ca; }
    .row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
    .btn-remove {
      position: absolute; top: 12px; right: 12px; background: #fee2e2; color: #b91c1c;
      border: none; padding: 4px 10px; border-radius: 6px; cursor: pointer; font-size: 12px; font-weight: 600;
    }
    .btn-add-seg {
      background: #e0e7ff; color: #4338ca; border: none; padding: 10px 16px;
      border-radius: 8px; font-weight: 600; cursor: pointer; margin-bottom: 20px;
    }
    .actions { display: flex; gap: 12px; flex-wrap: wrap; }
    .btn-save { background: #4338ca; color: #fff; border: none; padding: 12px 24px; border-radius: 8px; font-weight: 600; cursor: pointer; }
    .btn-cancel { background: #e5e7eb; color: #374151; text-decoration: none; padding: 12px 24px; border-radius: 8px; font-weight: 600; }
    .hint { font-size: 13px; color: #6b7280; line-height: 1.5; margin: -8px 0 16px; }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<h2>Thêm bài Dictation mới</h2>
<p class="sub">Chỉ Admin / Mentor — tách video YouTube thành từng đoạn với thời gian bắt đầu / kết thúc.</p>

<% if (request.getAttribute("error") != null) { %>
<div class="msg msg-error"><%= request.getAttribute("error") %></div>
<% } %>

<div class="card">
  <form action="<%= request.getContextPath() %>/dictation" method="post" id="dictation-form">
    <input type="hidden" name="action" value="save">

    <label>Tiêu đề bài học</label>
    <input type="text" name="title" required placeholder="VD: Hội thoại tiếng Trung cơ bản">

    <label>Link hoặc ID YouTube</label>
    <input type="text" name="youtubeId" required placeholder="VD: e20xmL3CgKE hoặc https://youtube.com/watch?v=...">
    <p class="hint">Mỗi đoạn bên dưới sẽ phát đúng khoảng thời gian (giây) trên video đó.</p>

    <label>Ngôn ngữ</label>
    <select name="language" required>
      <option value="Chinese">Tiếng Trung</option>
      <option value="Japanese">Tiếng Nhật</option>
    </select>

    <h3 style="margin: 24px 0 12px; font-size: 16px;">Các đoạn trong video</h3>
    <div id="segments-container"></div>

    <button type="button" class="btn-add-seg" onclick="addSegment()">+ Thêm đoạn</button>

    <div class="actions">
      <button type="submit" class="btn-save">Lưu bài dictation</button>
      <a href="<%= request.getContextPath() %>/dictation" class="btn-cancel">Hủy</a>
    </div>
  </form>
</div>

<script>
  let segIndex = 0;

  function addSegment() {
    segIndex++;
    const div = document.createElement('div');
    div.className = 'segment-block';
    div.innerHTML = `
      <button type="button" class="btn-remove" onclick="this.parentElement.remove()">Xóa</button>
      <h4>Đoạn #${segIndex}</h4>
      <div class="row-2">
        <div>
          <label>Bắt đầu (giây)</label>
          <input type="number" name="startTime" step="0.1" min="0" required placeholder="1.0">
        </div>
        <div>
          <label>Kết thúc (giây)</label>
          <input type="number" name="endTime" step="0.1" min="0" required placeholder="3.5">
        </div>
      </div>
      <label>Nội dung đúng (người học cần gõ)</label>
      <input type="text" name="originalText" required placeholder="VD: 你好 hoặc Ni hao">
      <label>Gợi ý nghĩa (tùy chọn)</label>
      <input type="text" name="meaning" placeholder="VD: Xin chào">
    `;
    document.getElementById('segments-container').appendChild(div);
  }

  addSegment();
  addSegment();
</script>
</body>
</html>

