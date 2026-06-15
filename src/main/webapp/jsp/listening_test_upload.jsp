<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String error = (String) request.getAttribute("error"); %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Tải file nghe</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; margin: 0; padding: 24px; background: #ffffff; color: #1f2937; }
        * { box-sizing: border-box; }

        .card { max-width: 650px; margin: 0 auto; background: #ffffff; border: 1px solid #e5e7eb; border-radius: 16px; padding: 30px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }

        h2 { margin-top: 0; color: #111827; font-size: 24px; margin-bottom: 25px; border-bottom: 2px solid #f3f4f6; padding-bottom: 15px;}

        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 8px; font-size: 14px; font-weight: 600; color: #374151; }

        input[type="text"], select, textarea {
            width: 100%; padding: 12px 16px; border: 1px solid #d1d5db; border-radius: 10px;
            font-size: 14px; font-family: inherit; background: #f9fafb; transition: all 0.2s; outline: none;
        }
        input[type="text"]:focus, select:focus, textarea:focus { border-color: #4338ca; background: #fff; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1);}

        input[type="file"] { width: 100%; padding: 15px; border: 2px dashed #cbd5e1; border-radius: 10px; background: #f8fafc; cursor: pointer; color: #475569; }

        textarea { min-height: 120px; resize: vertical; line-height: 1.5; }

        .btn-row { display: flex; gap: 15px; margin-top: 30px; }
        .btn {
            text-decoration: none; border: none; border-radius: 10px; padding: 14px 20px;
            font-size: 15px; font-weight: 600; cursor: pointer; transition: all 0.2s; text-align: center; flex: 1;
        }
        .btn-primary { background: #4338ca; color: #fff; }
        .btn-primary:hover { background: #3730a3; }
        .btn-secondary { background: #f3f4f6; color: #4b5563; }
        .btn-secondary:hover { background: #e5e7eb; color: #111827; }

        .alert { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; border-radius: 10px; padding: 12px 16px; margin-bottom: 20px; font-weight: 500; font-size: 14px;}
        .hint { font-size: 13px; color: #6b7280; margin-top: 8px; line-height: 1.5; }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>
<div class="card">
    <h2>🎵 Tải lên bài Test nghe mới</h2>

    <% if (error != null) { %>
    <div class="alert">⚠ <%= error %></div>
    <% } %>

    <form method="post" action="<%=request.getContextPath()%>/listening-test" enctype="multipart/form-data">
        <input type="hidden" name="action" value="upload">

        <div class="form-group">
            <label for="title">Tiêu đề bài nghe</label>
            <input type="text" id="title" name="title" placeholder="Ví dụ: Hội thoại tiếng Nhật cơ bản bài 1" required>
        </div>

        <div class="form-group">
            <label for="language">Ngôn ngữ</label>
            <select id="language" name="language">
                <option value="Japanese">Tiếng Nhật (Japanese)</option>
                <option value="Chinese">Tiếng Trung (Chinese)</option>
            </select>
        </div>

        <div class="form-group">
            <label for="audioFile">File âm thanh</label>
            <input type="file" id="audioFile" name="audioFile" accept=".mp3,.wav,.m4a,.ogg,audio/*" required>
            <div class="hint">Hỗ trợ các định dạng: .mp3, .wav, .m4a, .ogg. Tối đa 20MB.</div>
        </div>

        <div class="form-group">
            <label for="expectedText">Nội dung đáp án (Tùy chọn)</label>
            <textarea id="expectedText" name="expectedText" placeholder="Nhập nội dung chuẩn để hệ thống tự động chấm điểm cho học viên..."></textarea>
            <div class="hint">Nếu bỏ trống, học viên vẫn nghe và luyện tập được nhưng sẽ không có tính năng chấm điểm tự động.</div>
        </div>

        <div class="btn-row">
            <a href="<%=request.getContextPath()%>/listening-test" class="btn btn-secondary">Hủy bỏ</a>
            <button type="submit" class="btn btn-primary">Tải lên hệ thống</button>
        </div>
    </form>
</div>
</body>
</html>
