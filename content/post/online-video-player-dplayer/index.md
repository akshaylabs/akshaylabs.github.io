---
title: "Online Video Player with DPlayer"
date: 2024-11-21T14:00:00+05:30
description: "Interactive HTML5 MP4 and HLS stream player powered by DPlayer and hls.js with dynamic URL switching."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Web & Extensions"]
series: ["Media & Video Tooling"]
stage: "budding"
tags: ["streaming"]
alt: "Online video player illustration"
aliases: ["/online-video-player/"]
---

<link rel="stylesheet" href="/vendor/dplayer/DPlayer.min.css">

An embedded HTML5 media player powered by [DPlayer](https://github.com/DIYgod/DPlayer) and `hls.js`, supporting direct **MP4**, **WebM**, and **HLS (`.m3u8`)** stream URLs right inside the browser.

## Live Player

<div class="dplayer-embed">
  <div class="dp-header">
    <strong>DPlayer Stream</strong>
    <p>Paste any MP4, WebM, or HLS (.m3u8) stream URL and press Play or Enter</p>
  </div>
  <div class="dp-body">
    <div class="dp-controls">
      <input id="player-url" class="dp-input" value="https://live-par-2-abr.livepush.io/vod/bigbuckbunnyclip.mp4" placeholder="Enter an MP4, WebM, or .m3u8 stream URL" aria-label="Video stream URL">
      <button id="player-play-btn" class="dp-btn" type="button">Play <span id="extname">MP4</span></button>
    </div>
    <div id="dplayer-container"></div>
  </div>
</div>

<script src="/vendor/dplayer/hls.min.js"></script>
<script src="/vendor/dplayer/DPlayer.min.js"></script>
<script>
  (function () {
    const inputEl = document.getElementById('player-url');
    const playBtn = document.getElementById('player-play-btn');
    const extBadge = document.getElementById('extname');

    function detectFormat(url) {
      const clean = (url || '').split(/[?#]/)[0].toLowerCase();
      if (clean.endsWith('.m3u8')) return { label: 'HLS', type: 'hls' };
      if (clean.endsWith('.webm')) return { label: 'WEBM', type: 'normal' };
      return { label: 'MP4', type: 'normal' };
    }

    function updateBadge() {
      extBadge.textContent = detectFormat(inputEl.value.trim()).label;
    }

    const player = new DPlayer({
      container: document.getElementById('dplayer-container'),
      screenshot: true,
      preload: 'metadata',
      video: {
        url: inputEl.value.trim(),
        pic: '/img/default_img.png',
        type: 'auto',
      }
    });

    function loadStream() {
      const videoUrl = inputEl.value.trim();
      if (!videoUrl) return;
      const fmt = detectFormat(videoUrl);
      extBadge.textContent = fmt.label;
      player.switchVideo({ url: videoUrl, type: fmt.type });
      player.play();
    }

    inputEl.addEventListener('input', updateBadge);
    inputEl.addEventListener('keydown', function (e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        loadStream();
      }
    });
    playBtn.addEventListener('click', loadStream);
    updateBadge();
  })();
</script>

## Supported Formats & Notes

- **MP4 / WebM:** Handled natively via HTML5 `<video>`.
- **HLS (`.m3u8`):** Handled via self-hosted `hls.js` (`window.Hls`), allowing adaptive bitrate playback across Chromium, Firefox, and Safari.
- **Source Project:** [DIYgod/DPlayer on GitHub](https://github.com/DIYgod/DPlayer)
