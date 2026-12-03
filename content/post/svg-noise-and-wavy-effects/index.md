---
title: "SVG Fractal Noise & Wavy CSS Effects"
date: 2025-02-01T00:00:00+05:30
description: "Exploring SVG feTurbulence filters and requestAnimationFrame animations to create organic film grain and wavy text effects."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Web & Extensions"]
stage: "budding"
tags: ["svg", "css"]
alt: "Generative noise visual effect"
toc: true
aliases: ["/Noisy-effect-on-website/", "/noisy-effect-on-website/"]
---

Experiments using SVG `<feTurbulence>` fractal noise filters and `requestAnimationFrame` loops to render procedural film grain and animated water-like text distortion.

## Inspiration

- [Deta Surf](https://deta.surf/) and its [dithered footer asset](https://deta.surf/footer-32-yesdither-nomatte.gif)
- [Gaussian Noise Reference (Wikimedia)](https://upload.wikimedia.org/wikipedia/commons/5/5c/Image_gaussian_noise_example.png)

---

## 1. Fractal Noise Grain Overlay

Uses `<feTurbulence>` + `<feColorMatrix>` + discrete `<feComponentTransfer>` + `<feBlend mode="overlay">` over a fixed viewport container.

<iframe class="embed-frame" src="/demos/svg-noise/grain.html" height="240" loading="lazy" title="SVG Fractal Film Grain Demo"></iframe>

<details>
<summary>View HTML/CSS/JS Source (Grain Overlay)</summary>

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Noise Effect</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { min-height: 100vh; background: #141418; position: relative; overflow: hidden; }
    .noise-container {
      position: fixed;
      inset: 0;
      filter: url(#noise);
      pointer-events: none;
      background: rgba(255, 255, 255, 0.08);
    }
    .noise-svg { position: fixed; width: 0; height: 0; }
  </style>
</head>
<body>
  <div class="noise-container"></div>

  <svg class="noise-svg">
    <defs>
      <filter id="noise">
        <feTurbulence type="fractalNoise" baseFrequency="0.85" numOctaves="4" stitchTiles="stitch"/>
        <feColorMatrix type="saturate" values="0.15"/>
        <feComponentTransfer>
          <feFuncR type="discrete" tableValues="0 0.5 1"/>
          <feFuncG type="discrete" tableValues="0 0.5 1"/>
          <feFuncB type="discrete" tableValues="0 0.5 1"/>
        </feComponentTransfer>
        <feGaussianBlur stdDeviation="0.5"/>
        <feBlend mode="overlay" in="SourceGraphic" result="blend"/>
      </filter>
    </defs>
  </svg>

  <script>
    document.addEventListener('DOMContentLoaded', function () {
      const noiseFilter = document.querySelector('#noise feTurbulence');
      let seed = Math.random() * 100;

      function updateNoise() {
        if (!noiseFilter) return;
        seed += 0.02;
        const baseFreq = 0.85 + Math.sin(seed) * 0.02;
        const numOctaves = Math.max(1, Math.round(4 + Math.sin(seed * 0.7)));

        noiseFilter.setAttribute('baseFrequency', `${baseFreq.toFixed(4)} ${baseFreq.toFixed(4)}`);
        noiseFilter.setAttribute('numOctaves', numOctaves);
        if (Math.random() < 0.1) {
          noiseFilter.setAttribute('seed', Math.floor(Math.random() * 100));
        }
        requestAnimationFrame(updateNoise);
      }

      updateNoise();
    });
  </script>
</body>
</html>
```

</details>

---

## 2. Wavy SVG Turbulence Animation

Combines low-frequency `feTurbulence` with `<feDisplacementMap>` to create a fluid, water-ripple distortion across typography.

<iframe class="embed-frame" src="/demos/svg-noise/wavy.html" height="300" loading="lazy" title="Wavy SVG Turbulence Demo"></iframe>

![Ripple Noise Reference](noise.jpg)

<details>
<summary>View HTML/CSS/JS Source (Wavy Turbulence)</summary>

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Wavy Noise Exploration</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      min-height: 100vh;
      display: flex;
      justify-content: center;
      align-items: center;
      background-color: #f0f0f0;
      padding: 20px;
    }
    .noise-container {
      width: 100%;
      height: 500px;
      position: relative;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
      border-radius: 15px;
      box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    }
    .noise-svg { position: fixed; width: 0; height: 0; }
    .text-container {
      font-size: 5em;
      font-weight: bold;
      color: #222;
      filter: url(#water-effect);
    }
  </style>
</head>
<body>
  <svg class="noise-svg">
    <defs>
      <filter id="noise-wavy">
        <feTurbulence type="fractalNoise" baseFrequency="0.025" numOctaves="1" stitchTiles="stitch"/>
        <feDisplacementMap in="SourceGraphic" scale="4.5" xChannelSelector="R" yChannelSelector="G"/>
        <feColorMatrix type="saturate" values="0.04"/>
      </filter>
      <filter id="water-effect">
        <feTurbulence type="fractalNoise" baseFrequency="0.008" numOctaves="1" stitchTiles="stitch"/>
        <feDisplacementMap in="SourceGraphic" scale="6.5" xChannelSelector="R" yChannelSelector="G"/>
        <feColorMatrix type="saturate" values="0.03"/>
      </filter>
    </defs>
  </svg>
  <div class="noise-container" style="filter: url(#noise-wavy);">
    <div class="text-container">Hello World</div>
  </div>

  <script>
    document.addEventListener('DOMContentLoaded', function () {
      const filters = [
        document.querySelector('#noise-wavy > feTurbulence'),
        document.querySelector('#water-effect > feTurbulence'),
      ];

      function createWavyAnimation(filter) {
        if (!filter) return;
        const initialFreq = parseFloat(filter.getAttribute('baseFrequency'));
        let time = 0;

        function animate() {
          time += 0.03;
          const dynamicFreq = Math.max(0.004, initialFreq + Math.sin(time) * 0.0015);
          filter.setAttribute('baseFrequency', `${dynamicFreq.toFixed(5)} ${dynamicFreq.toFixed(5)}`);
          requestAnimationFrame(animate);
        }
        animate();
      }

      filters.forEach(createWavyAnimation);
    });
  </script>
</body>
</html>
```

</details>

---

## 3. Wavy Effect Frequency Comparison

Side-by-side comparison across 6 `baseFrequency` (`0.007`–`0.012`) and `scale` (`3.5` / `4.5`) combinations.

<iframe class="embed-frame" src="/demos/svg-noise/comparison.html" height="360" loading="lazy" title="Wavy Effect Frequency Comparison"></iframe>

<details>
<summary>View HTML/CSS/JS Source (6-Card Comparison Grid)</summary>

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Wavy Noise Water Effect Comparison</title>
</head>
<body>
  <!-- Six <filter id="water-effect-1..6"> definitions oscillating smoothly around their initial baseFrequency -->
  <script>
    document.addEventListener('DOMContentLoaded', function () {
      document.querySelectorAll('svg > defs > filter > feTurbulence').forEach(function (filter, idx) {
        const initialFreq = parseFloat(filter.getAttribute('baseFrequency'));
        let time = idx * 0.5;
        function animate() {
          time += 0.025;
          const dynamicFreq = Math.max(0.004, initialFreq + Math.sin(time) * 0.001);
          filter.setAttribute('baseFrequency', `${dynamicFreq.toFixed(5)} ${dynamicFreq.toFixed(5)}`);
          requestAnimationFrame(animate);
        }
        animate();
      });
    });
  </script>
</body>
</html>
```

</details>
