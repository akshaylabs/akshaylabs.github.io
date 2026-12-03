---
title: "Code Alteration: URL Proxy & Blob DOM Injection"
date: 2025-04-30T00:00:00+05:30
description: "Experiments in proxying external pages into same-origin Blob URLs to customize viewport behavior and suppress ad elements."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Web & Extensions"]
series: ["Chrome Extensions & Web Hacks"]
stage: "budding"
tags: ["javascript", "dom-injection", "iframe"]
alt: "URL proxy and blob injection diagram"
toc: true
aliases: ["/url_proxy_blob_local_load/"]
---

## Background & Problem

While building an AI-generated presentation with [**Gamma.app**](https://gamma.app/), I noticed the published webpage injected a clickable watermark button — a common pattern across free hosting platforms like Vercel, Netlify, and Ploomber.io. I wanted to explore how far DOM manipulation and local Blob proxying could go in removing injected banners cleanly.

---

## 1. Initial Experiments on Gamma.app

### Direct JS Code Injection
Tried injecting JavaScript directly into the slide text area; sanitization mechanisms blocked execution.

### SVG & HTML Injection via Embed Option
Embedding an `<svg>` or HTML payload inside an `<iframe>` bypassed basic text sanitization (`<script>` inside `<svg>`), though iframe sandboxing prevented altering elements in the parent page.

```html
<!-- SVG script probe -->
<svg xmlns="http://www.w3.org/2000/svg">
  <script>alert('SVG XSS')</script>
</svg>

<!-- Inline event handler probe -->
<img src="x" onerror="alert('XSS')">
```

### Cross-Origin Iframe Access Test

```js
try {
    console.log(window.parent.location.href);
} catch (e) {
    console.log('Cannot access parent document:', e.message);
}
```

---

## 2. Custom HTML Wrapper Approach

To bypass cross-origin iframe isolation, I built a custom HTML wrapper that fetches the target markup, injects DOM cleanup scripts into `<head>`, and loads the modified HTML into a same-origin `Blob` URL.

<div class="embed-responsive">
  <iframe
    src="https://astraos-url-proxy-blob-local-load.static.hf.space"
    sandbox="allow-scripts allow-same-origin allow-popups"
    loading="lazy"
    title="URL Proxy Blob Wrapper Demo"
  ></iframe>
</div>

- [Open Live Wrapper Preview](https://astraos-url-proxy-blob-local-load.static.hf.space)

---

## 3. Offline Download & Pre-Render Removal

Injecting a `MutationObserver` script into `<head>` removed matching ad/watermark selectors (`.css-1c6hcbi`, `.chakra-button__group.css-1ayoy1w`) immediately as nodes appeared:
```html
<script>
(function() {
    // List of selectors to target
    const SELECTORS = [
        '.css-1c6hcbi',
        '.chakra-button__group.css-1ayoy1w'
    ];

    // Remove or hide all matching elements
    function removeTargets(root = document) {
        const els = root.querySelectorAll(SELECTORS.join(','));
        els.forEach(el => {
            el.style.display = 'none';
            el.remove();
        });
    }

    // Initial removal as soon as possible
    removeTargets();

    // Also on DOMContentLoaded and load
    document.addEventListener('DOMContentLoaded', () => removeTargets());
    window.addEventListener('load', () => removeTargets());

    // Watch for dynamically added nodes
    const observer = new MutationObserver(mutations => {
        for (const { addedNodes } of mutations) {
            addedNodes.forEach(node => {
                if (node.nodeType !== 1) return;
                // If this node itself matches
                if (node.matches && node.matches(SELECTORS.join(','))) {
                    node.style.display = 'none';
                    node.remove();
                }
                // Or any of its descendants
                removeTargets(node);
            });
        }
    });

    observer.observe(document.documentElement || document.body, {
        childList: true,
        subtree: true
    });
})();
</script>
```
✅ It worked beautifully — the ad button didn’t even flicker before being removed. A seamless experience for the user! 💨

---

## 4. Custom Embed Page (Version 1)

Initial wrapper fetching the remote page and injecting the element-removal script:

<details>
<summary>View Full Wrapper HTML — Version 1 (130 lines)</summary>

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Custom Embed for Gamma Site</title>
  <style>
    html, body { margin: 0; padding: 0; height: 100%; overflow: hidden; }
    #custom-iframe { width: 100%; height: 100%; border: none; }
  </style>
</head>
<body>
  <iframe id="custom-iframe" sandbox="allow-scripts allow-same-origin"></iframe>
  <script>
  (async function() {
    const targetUrl = 'https://akshay-365-9vx6m3k.gamma.site/';
    const proxyUrl = `https://embed-proxy-prod.gamma-app.workers.dev/?alt_url=${targetUrl}`;

    try {
      console.log('Fetching proxy URL:', proxyUrl);
      const res = await fetch(proxyUrl, { mode: 'cors' });
      if (!res.ok) {
        const errorText = await res.text().catch(() => 'No response text');
        throw new Error(`Fetch failed with status ${res.status}: ${errorText}`);
      }
      let html = await res.text();
      console.log('Fetched HTML length:', html.length);

      // Injection payload: custom script to hide elements
const scriptContent = `
(function() {
  try {
    console.log('Custom embed script loaded in iframe');

    const SELECTORS = [
      '.css-1c6hcbi',
      '.chakra-button__group.css-1ayoy1w'
    ];

    function hideTargets(root = document) {
      // Make sure root is an Element or Document before calling querySelectorAll
      if (root.querySelectorAll) {
        SELECTORS.forEach(selector => {
          root.querySelectorAll(selector).forEach(el => {
            console.log('Hiding element:', el);
            el.style.display = 'none';
          });
        });
      }
    }

    function setupObserver() {
      if (!document.body) {
        console.warn('Body not ready, retrying in 100ms...');
        return setTimeout(setupObserver, 100);
      }

      hideTargets();

      const observer = new MutationObserver(mutations => {
        for (const mutation of mutations) {
          if (mutation.type === 'childList') {
            mutation.addedNodes.forEach(node => {
              if (node.nodeType === Node.ELEMENT_NODE) {
                hideTargets(node);
              }
            });
          } else if (mutation.type === 'attributes') {
            if (mutation.target.matches(SELECTORS.join(','))) {
              console.log('Hiding updated element:', mutation.target);
              mutation.target.style.display = 'none';
            }
          }
        }
      });

      observer.observe(document.body, {
        childList: true,
        subtree: true,
        attributes: true,
        attributeFilter: ['class']
      });

      console.log('MutationObserver set up!');
    }

    if (document.readyState === 'complete' || document.readyState === 'interactive') {
      setupObserver();
    } else {
      document.addEventListener('DOMContentLoaded', setupObserver);
    }
  } catch (err) {
    console.error('Error in injected script:', err);
  }
})();
`;

const injection = `<script>${scriptContent}<\/script>`;


      // Inject script into <head> to avoid breaking body scripts
      if (html.includes('</head>')) {
        html = html.replace(/<\/head>/i, injection + '</head>');
      } else {
        console.warn('No </head> tag found, prepending script');
        html = injection + html;
      }

      // Create Blob for same-origin iframe
      const blob = new Blob([html], { type: 'text/html' });
      const blobUrl = URL.createObjectURL(blob);

      const iframe = document.getElementById('custom-iframe');
      iframe.src = blobUrl;

      // Clean up Blob URL after load
      iframe.onload = () => {
        console.log('Iframe loaded');
        URL.revokeObjectURL(blobUrl);
      };

    } catch (err) {
      console.error('Error in fetch or injection:', err);
      document.body.innerHTML = `<p style="color:red;">Error loading content: ${err.message}</p>`;
    }
  })();
  </script>
</body>
</html>
```

</details>

### Observations on Version 1

- Occasionally only the layout shell loaded without full content.
- Responsiveness inside the embedded frame remained fixed to desktop dimensions.

---

## 5. Improved Wrapper (Version 2)

Refined wrapper loading via Blob URL with improved error handling and viewport meta injection:

<details>
<summary>View Full Wrapper HTML — Version 2 (105 lines)</summary>

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1"><!-- your own page remains responsive -->
  <title>Responsive Gamma Embed</title>
  <style>
    html, body { margin: 0; padding: 0; height: 100%; overflow: hidden; }
    #custom-iframe { width: 100%; height: 100%; border: none; }
  </style>
</head>
<body>
  <iframe id="custom-iframe" sandbox="allow-scripts allow-same-origin allow-top-navigation-by-user-activation allow-popups"></iframe>
  <script>
  (async function() {
    const targetUrl = 'https://akshay-365-9vx6m3k.gamma.site/';
    const proxyUrl = `https://embed-proxy-prod.gamma-app.workers.dev/?alt_url=${targetUrl}`;

    try {
      // forward your UA so SSR can pick mobile vs desktop
      const res = await fetch(proxyUrl, {
        mode: 'cors',
        headers: {
          'Accept': 'text/html',
          'User-Agent': navigator.userAgent
        }
      });
      if (!res.ok) throw new Error(`Status ${res.status}`);
      let html = await res.text();

      // --- 1) Inject viewport meta if missing ---
      if (!/<meta\s+name=["']viewport["']/i.test(html)) {
        html = html.replace(
          /<head([^>]*)>/i,
          headTag => headTag +
            '\n  <meta name="viewport" content="width=device-width, initial-scale=1">\n'
        );
      }

      // --- 2) Inject your hide-elements script ---
      const scriptContent = `
      (function() {
        try {
          const SELECTORS = [
            '.css-1c6hcbi',
            '.chakra-button__group.css-1ayoy1w'
          ];
          function hideTargets(root = document) {
            if (root.querySelectorAll) {
              SELECTORS.forEach(sel => {
                root.querySelectorAll(sel).forEach(el => el.style.display = 'none');
              });
            }
          }
          function setup() {
            if (!document.body) return setTimeout(setup, 100);
            hideTargets();
            new MutationObserver(muts => {
              muts.forEach(m => {
                if (m.type === 'childList') {
                  m.addedNodes.forEach(n => {
                    if (n.nodeType === Node.ELEMENT_NODE) hideTargets(n);
                  });
                } else if (m.type === 'attributes' && m.target.matches(SELECTORS.join(','))) {
                  m.target.style.display = 'none';
                }
              });
            }).observe(document.body, {
              childList: true,
              subtree: true,
              attributes: true,
              attributeFilter: ['class']
            });
          }
          if (document.readyState !== 'loading') setup();
          else document.addEventListener('DOMContentLoaded', setup);
        } catch (e) {
          console.error('Injected script error:', e);
        }
      })();
      `;
      const injection = `<script>${scriptContent}<\/script>`;

      // add before </head> so responsive CSS & your script both load early
      if (html.match(/<\/head>/i)) {
        html = html.replace(/<\/head>/i, injection + '</head>');
      } else {
        html = injection + html;
      }

      // serve via blob so same-origin + your script can run
      const blob = new Blob([html], { type: 'text/html' });
      const url = URL.createObjectURL(blob);
      const iframe = document.getElementById('custom-iframe');
      iframe.src = url;
      iframe.onload = () => URL.revokeObjectURL(url);

    } catch (err) {
      console.error('Embed error:', err);
      document.body.innerHTML = `<p style="color:red;">Error loading embed: ${err.message}</p>`;
    }
  })();
  </script>
</body>
</html>
```

</details>

### Outcome & Future Improvements

- The layout-only load issue was resolved, though viewport responsiveness inside the third-party page still needs responsive CSS overrides.
- Future goals: apply pre-render ad suppression before paint (avoiding the brief initial flash) and inject fluid mobile viewport styling inside the frame.

## Takeaways

Fetching remote pages into a same-origin Blob wrapper enables DOM inspection, layout tweaks, and element cleanup inside otherwise sandboxed embeds.
