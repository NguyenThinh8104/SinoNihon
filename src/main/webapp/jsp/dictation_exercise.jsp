<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, model.DictationVideo, model.DictationSentence" %>
<%
  DictationVideo video = (DictationVideo) request.getAttribute("video");
  List<DictationSentence> sentences = (List<DictationSentence>) request.getAttribute("sentences");
  Set<Integer> completedIds = (Set<Integer>) request.getAttribute("completedIds");
  if (completedIds == null) completedIds = Collections.emptySet();
  int firstOpenIndex = 0;
  if (sentences != null) {
    for (int i = 0; i < sentences.size(); i++) {
      if (!completedIds.contains(sentences.get(i).getSentenceId())) {
        firstOpenIndex = i;
        break;
      }
      if (i == sentences.size() - 1) firstOpenIndex = sentences.size();
    }
  }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Practice: <%= video.getTitle() %></title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Inter', sans-serif; background: #ffffff; margin: 0; padding: 24px; color: #1f2937; }
    * { box-sizing: border-box; }

    .container { max-width: 1200px; margin: 0 auto; display: flex; gap: 30px; }

    .video-section { flex: 1; max-width: 55%; }
    h2 { margin-top: 0; color: #111827; font-size: 22px; margin-bottom: 20px;}

    .video-wrapper {
      position: relative; padding-bottom: 56.25%; height: 0;
      border-radius: 16px; overflow: hidden; box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1);
      border: 1px solid #e5e7eb;
    }
    #youtube-player,
    .video-wrapper iframe {
      position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0;
    }

    .segment-indicator {
      margin-top: 12px; padding: 10px 14px; background: #eef2ff; border-radius: 8px;
      font-size: 13px; color: #4338ca; font-weight: 500;
    }

    .tip-box { margin-top: 20px; padding: 15px; background: #f9fafb; border-radius: 12px; border-left: 4px solid #4338ca; font-size: 14px; color: #4b5563; line-height: 1.5;}

    .dictation-section {
      flex: 1; background: #f9fafb; padding: 25px; border-radius: 16px;
      border: 1px solid #e5e7eb; height: calc(100vh - 48px); overflow-y: auto;
    }
    h3 { margin-top: 0; font-size: 18px; color: #111827; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px; margin-bottom: 20px;}

    .sentence-box { background: #ffffff; border: 1px solid #e5e7eb; border-radius: 12px; padding: 20px; margin-bottom: 15px; transition: all 0.3s; }
    .sentence-box.active { border-color: #4338ca; box-shadow: 0 4px 15px rgba(67, 56, 202, 0.15); }
    .sentence-box.correct { border-color: #10b981; background: #ecfdf5; }
    .sentence-box.near { border-color: #f59e0b; background: #fffbeb; }
    .sentence-box.locked { opacity: 0.55; pointer-events: none; }
    .sentence-box.locked .meaning-hint { display: none; }

    .controls { display: flex; gap: 10px; margin-bottom: 12px; flex-wrap: wrap; }
    .btn-play, .btn-check {
      border: none; padding: 6px 12px; border-radius: 6px; cursor: pointer;
      font-size: 13px; font-weight: 600; transition: background 0.2s;
    }
    .btn-play { background: #e0e7ff; color: #4338ca; }
    .btn-play:hover { background: #c7d2fe; }
    .btn-check { background: #4338ca; color: #fff; }
    .btn-check:hover { background: #3730a3; }
    .btn-check:disabled { opacity: 0.5; cursor: not-allowed; }

    .input-row { display: flex; gap: 8px; margin-bottom: 8px; }
    .input-area {
      flex: 1; padding: 12px 16px; border: 1px solid #d1d5db; border-radius: 8px;
      font-size: 15px; outline: none; transition: all 0.2s; font-family: inherit;
    }
    .input-area:focus { border-color: #4338ca; box-shadow: 0 0 0 3px rgba(67, 56, 202, 0.1); }
    .sentence-box.correct .input-area { background: #d1fae5; border-color: #10b981; color: #065f46; font-weight: 500;}

    .feedback { font-size: 14px; font-weight: 600; min-height: 20px; margin-bottom: 5px;}
    .text-correct { color: #059669; }
    .text-wrong { color: #dc2626; }
    .text-near { color: #d97706; }

    .meaning-hint { font-size: 13px; color: #6b7280; font-style: italic; background: #f3f4f6; padding: 8px 12px; border-radius: 6px;}

    @media (max-width: 900px) { .container { flex-direction: column; } .video-section { max-width: 100%; } .dictation-section { height: auto; max-height: 600px;} }
  </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard-pages.css">
</head>
<body>

<div class="container">
  <div class="video-section">
    <h2><%= video.getTitle() %></h2>
    <div class="video-wrapper">
      <div id="youtube-player"></div>
    </div>
    <div class="segment-indicator" id="segment-indicator">Chọn một câu bên phải để nghe đoạn tương ứng.</div>
    <div class="tip-box">
      💡 <b>Mẹo học:</b> Làm lần lượt từng câu — trả lời <b>đúng</b> mới mở câu tiếp theo. Bấm <b>Kiểm tra</b> hoặc <b>Enter</b>.
    </div>
  </div>

  <div class="dictation-section">
    <h3>📝 Danh sách câu (<%= sentences != null ? sentences.size() : 0 %> đoạn)</h3>
    <% if(sentences != null) {
      for(int i = 0; i < sentences.size(); i++) {
        DictationSentence s = sentences.get(i);
        boolean done = completedIds.contains(s.getSentenceId());
        boolean locked = i > firstOpenIndex;
        String boxClass = "sentence-box" + (done ? " correct" : "") + (locked ? " locked" : "");
    %>
    <div class="<%= boxClass %>" id="box-<%= s.getSentenceId() %>"
         data-start="<%= s.getStartTime() %>"
         data-end="<%= s.getEndTime() %>"
         data-index="<%= i + 1 %>"
         data-order="<%= i %>">

      <div class="controls">
        <button type="button" class="btn-play" id="btn-play-<%= s.getSentenceId() %>"
                data-sentence-id="<%= s.getSentenceId() %>"
                <%= locked ? "disabled" : "" %>>
          ▶ Nghe đoạn <%= (i+1) %> (<%= String.format("%.1f", s.getStartTime()) %>s – <%= String.format("%.1f", s.getEndTime()) %>s)
        </button>
        <% if (locked) { %>
        <span style="font-size:12px;color:#9ca3af;align-self:center;">🔒 Hoàn thành câu trước để mở</span>
        <% } %>
      </div>

      <div class="input-row">
        <input type="text" class="input-area" id="input-<%= s.getSentenceId() %>"
               placeholder="<%= locked ? "Hoàn thành câu trước..." : "Nhập nội dung bạn nghe được..." %>"
               autocomplete="off"
               <%= (done || locked) ? "disabled" : "" %>
               data-sentence-id="<%= s.getSentenceId() %>"
               onkeydown="if(event.key==='Enter'){ event.preventDefault(); verifyAnswer(<%= s.getSentenceId() %>); }"
               onfocus="onSentenceFocus(<%= s.getSentenceId() %>)">
        <button type="button" class="btn-check" id="btn-check-<%= s.getSentenceId() %>"
                data-sentence-id="<%= s.getSentenceId() %>"
                <%= (done || locked) ? "disabled" : "" %>>Kiểm tra</button>
      </div>

      <div class="feedback" id="fb-<%= s.getSentenceId() %>"></div>
      <% if(s.getMeaning() != null && !s.getMeaning().isBlank()) { %>
      <div class="meaning-hint">💡 Gợi ý nghĩa: <%= s.getMeaning() %></div>
      <% } %>
    </div>
    <%  }
    } else { %>
    <p style="color:#6b7280;">Chưa có đoạn nào cho video này.</p>
    <% } %>
  </div>
</div>

<script src="https://www.youtube.com/iframe_api"></script>
<script>
  const ctx = '<%= request.getContextPath() %>';
  var player = null;
  var playerReady = false;
  var currentEndTimer = null;
  var pendingPlay = null;

  function onYouTubeIframeAPIReady() {
    player = new YT.Player('youtube-player', {
      height: '100%',
      width: '100%',
      videoId: '<%= video.getYoutubeId() %>',
      playerVars: {
        playsinline: 1,
        rel: 0,
        modestbranding: 1,
        enablejsapi: 1,
        origin: window.location.origin
      },
      events: {
        onReady: function() {
          playerReady = true;
          if (pendingPlay) {
            const p = pendingPlay;
            pendingPlay = null;
            playSegment(p.boxId);
          }
        },
        onError: function(e) {
          console.error('YouTube error', e.data);
          document.getElementById('segment-indicator').textContent =
            'Lỗi phát video — thử tải lại trang.';
        }
      }
    });
  }

  function isLocked(box) {
    return box && box.classList.contains('locked');
  }

  function getBox(sentenceId) {
    return document.getElementById('box-' + sentenceId);
  }

  function onSentenceFocus(sentenceId) {
    const box = getBox(sentenceId);
    if (isLocked(box)) {
      const openBox = document.querySelector('.sentence-box:not(.locked):not(.correct)');
      if (openBox) {
        const inp = openBox.querySelector('.input-area:not([disabled])');
        if (inp) inp.focus();
      }
      return;
    }
    document.querySelectorAll('.sentence-box').forEach(b => b.classList.remove('active'));
    box.classList.add('active');
  }

  function stopSegmentTimer() {
    if (currentEndTimer) {
      clearInterval(currentEndTimer);
      currentEndTimer = null;
    }
  }

  function unlockNext(box) {
    const next = box.nextElementSibling;
    if (!next || !next.classList.contains('sentence-box')) return;

    next.classList.remove('locked');
    const inp = next.querySelector('.input-area');
    const btnPlay = next.querySelector('.btn-play');
    const btnCheck = next.querySelector('.btn-check');
    if (inp) {
      inp.disabled = false;
      inp.placeholder = 'Nhập nội dung bạn nghe được...';
    }
    if (btnPlay) btnPlay.disabled = false;
    if (btnCheck) btnCheck.disabled = false;
    const lockHint = next.querySelector('.controls span');
    if (lockHint) lockHint.remove();

    next.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    setTimeout(function() {
      if (inp) inp.focus();
    }, 400);
  }

  function playSegment(boxId) {
    const box = getBox(boxId);
    if (!box || isLocked(box)) return;

    const startTime = parseFloat(box.dataset.start);
    const endTime = parseFloat(box.dataset.end);
    const index = parseInt(box.dataset.index, 10);

    if (isNaN(startTime) || isNaN(endTime)) return;

    document.querySelectorAll('.sentence-box').forEach(b => b.classList.remove('active'));
    box.classList.add('active');
    document.getElementById('segment-indicator').textContent =
      'Đang phát đoạn #' + index + ' (' + startTime.toFixed(1) + 's → ' + endTime.toFixed(1) + 's)';

    if (!playerReady || !player || typeof player.seekTo !== 'function') {
      pendingPlay = { boxId: boxId };
      document.getElementById('segment-indicator').textContent = 'Đang tải trình phát video...';
      return;
    }

    stopSegmentTimer();

    function startPlayback() {
      try {
        player.seekTo(startTime, true);
        player.playVideo();
      } catch (err) {
        console.error(err);
        return;
      }
      runEndTimer(endTime);
    }

    try {
      player.pauseVideo();
      setTimeout(startPlayback, 150);
    } catch (err) {
      startPlayback();
    }
  }

  function runEndTimer(endTime) {
    currentEndTimer = setInterval(function() {
      try {
        if (!player || typeof player.getCurrentTime !== 'function') {
          stopSegmentTimer();
          return;
        }
        const t = player.getCurrentTime();
        if (t >= endTime - 0.05) {
          player.pauseVideo();
          stopSegmentTimer();
        }
      } catch (err) {
        stopSegmentTimer();
      }
    }, 250);
  }

  function verifyAnswer(sentenceId) {
    const box = document.getElementById('box-' + sentenceId);
    const input = document.getElementById('input-' + sentenceId);
    const fb = document.getElementById('fb-' + sentenceId);
    const btnCheck = document.getElementById('btn-check-' + sentenceId);
    const answer = input.value.trim();

    if (!answer) {
      fb.innerHTML = 'Hãy nhập đáp án trước khi kiểm tra.';
      fb.className = 'feedback text-wrong';
      return;
    }

    btnCheck.disabled = true;
    fb.innerHTML = 'Đang kiểm tra...';
    fb.className = 'feedback';

    const body = new URLSearchParams();
    body.append('action', 'check');
    body.append('sentenceId', sentenceId);
    body.append('answer', answer);

    fetch(ctx + '/dictation', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
      body: body.toString()
    })
    .then(r => r.json())
    .then(data => {
      btnCheck.disabled = false;
      if (data.correct) {
        fb.innerHTML = '✔ ' + (data.message || 'Chính xác!');
        fb.className = 'feedback text-correct';
        box.classList.add('correct');
        box.classList.remove('near');
        input.disabled = true;
        btnCheck.disabled = true;
        saveProgress(sentenceId);
        unlockNext(box);
      } else if (data.near) {
        fb.innerHTML = '△ ' + (data.message || 'Gần đúng');
        fb.className = 'feedback text-near';
        box.classList.add('near');
        box.classList.remove('correct');
      } else {
        fb.innerHTML = '✗ ' + (data.message || 'Chưa đúng');
        fb.className = 'feedback text-wrong';
        box.classList.remove('correct', 'near');
      }
    })
    .catch(() => {
      btnCheck.disabled = false;
      fb.innerHTML = 'Lỗi kết nối — thử lại.';
      fb.className = 'feedback text-wrong';
    });
  }

  document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('.btn-play').forEach(function(btn) {
      btn.addEventListener('click', function(e) {
        e.preventDefault();
        const id = btn.getAttribute('data-sentence-id');
        if (id) playSegment(parseInt(id, 10));
      });
    });
    document.querySelectorAll('.btn-check').forEach(function(btn) {
      btn.addEventListener('click', function() {
        const id = btn.getAttribute('data-sentence-id');
        if (id) verifyAnswer(parseInt(id, 10));
      });
    });

    const firstOpen = document.querySelector('.sentence-box:not(.locked):not(.correct) .input-area');
    if (firstOpen) {
      setTimeout(function() { firstOpen.focus(); }, 500);
    }
  });

  function saveProgress(sentenceId) {
    const body = new URLSearchParams();
    body.append('action', 'markDone');
    body.append('sentenceId', sentenceId);
    fetch(ctx + '/dictation', { method: 'POST', body: body.toString() })
      .then(r => { if (r.ok) console.log('Saved'); })
      .catch(err => console.error(err));
  }
</script>

</body>
</html>

