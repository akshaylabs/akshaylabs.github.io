---
title: "One-Click Screenshot to AI — Chrome Extension Mod"
date: 2025-08-02T00:00:00+05:30
lastmod: 2025-08-28T00:00:00+05:30
description: "Modifying the GoFullPage Chrome extension with JavaScript to capture full-page screenshots and auto-upload them to Google AI Studio."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Web & Extensions"]
series: ["Chrome Extensions & Web Hacks"]
stage: "evergreen"
tags: ["javascript", "chrome-extension", "ai", "automation", "manifest-v3"]
alt: "One-Click Screenshot to AI Chrome extension mod"
toc: true
aliases: ["/ai-extension-chrome-screenshot/"]
---

This story begins with a simple goal during my Tata micro-internship on Generative AI 🎓. I wanted to find a clever way to automate the course, by using the course material itself—specifically, the images and screenshots—as input for an AI.

## The Spark of an Idea

My plan was to take full-page screenshots of the course content and feed them to a powerful AI model to summarize, analyze, or answer questions. This felt like a practical way to apply the concepts I was learning.

## Assembling the Toolkit

To bring this idea to life, I chose two key tools:

- **The AI Brain:** [Google AI Studio (Gemini)](#gemini-reference-link) for multimodal image understanding.
- **The Screenshot Tool:** [GoFullPage - Full Page Screen Capture](#gofullpage-reference-links) for reliable full-page captures.

## Hitting a Wall

GoFullPage excelled at taking screenshots, but it had no built-in way to send the captured image directly to an AI platform like Google AI Studio. Manually saving and re-uploading each capture defeated the purpose of automation.

## Modifying the Extension

Chrome extensions are built from HTML, CSS, and JavaScript, so I unpacked the GoFullPage source code and integrated a **"Send to AI Studio"** action directly into the extension UI.

---

## Explore the Code & Diff Analysis

### Directory Comparison Overview

<object class="embed-frame" data="/downloads/one-click-screenshot-to-ai-extension/changes.pdf" type="application/pdf" height="540" aria-label="Directory comparison PDF">
  <div class="embed-fallback-card">
    <strong>Inline PDF preview is unavailable in this browser view.</strong>
    <p>Open or download the directory comparison summary directly using the links below.</p>
    <div class="download-cta-row">
      <a href="/downloads/one-click-screenshot-to-ai-extension/changes.pdf" target="_blank" rel="noopener noreferrer" class="download-cta">Open changes.pdf</a>
    </div>
  </div>
</object>

### Deep Diff Analysis

Explore the interactive line-by-line Diffoscope report between the original extension and the modified build (note: the standalone Diffoscope report renders in its native light stylesheet):

<iframe class="embed-frame" src="/downloads/one-click-screenshot-to-ai-extension/index.html" height="720" title="Interactive diff analysis"></iframe>

<div class="download-cta-row">
  <a href="/downloads/one-click-screenshot-to-ai-extension/index.html" target="_blank" rel="noopener noreferrer">Open Interactive Diff Report (`index.html`)</a>
  <span>&middot;</span>
  <a href="/downloads/one-click-screenshot-to-ai-extension/diff.pdf" target="_blank" rel="noopener noreferrer">Open Deep Diff Analysis PDF (`diff.pdf`)</a>
</div>

---

## Technical Deep Dive: What Changed

### 1. `manifest.json` (Permissions & Shortcut)
- **Host Permissions:** Granted permission to interact with `aistudio.google.com`.
- **New Permissions:** Added `tabs` and `downloads` permissions to manage the target tab and screenshot data.
- **Keyboard Shortcut:** Added `Ctrl+Shift+Q` to capture and send to AI Studio in one step.

### 2. `capture.html` (The User Interface)
- **AI Studio Button:** Added an `<a>` control with ID `btn-aistudio` and a "Send to AI Studio" tooltip in the header bar.

### 3. `js/background/index.js` (Background Script)
- **Message Listener:** Listens for `sendToAIStudio` messages from the capture page.
- **Tab Management:** Focuses an existing AI Studio tab if open, or creates a new tab.
- **Script Injection:** Injects `simulateFileDrop` to programmatically attach the screenshot onto the target page.

### 4. `capture.*.js` (Frontend Script)
- **Event Listener:** Hooks `#btn-aistudio`, converts the screenshot into a Base64 `dataURL`, and dispatches it to the background script.

---

## Bonus: Minimalist Custom Script

Alongside modifying GoFullPage, I wrote a barebones single-purpose screenshot extension from scratch with zero extra UI overhead:

- **Download Custom Extension:** [custom_extension.zip](/downloads/one-click-screenshot-to-ai-extension/custom_extension.zip)

---

## References & Tools

### GoFullPage Reference Links
- **Official Website:** [gofullpage.com](https://gofullpage.com/)
- **Chrome Web Store:** [GoFullPage on Chrome Web Store](https://chromewebstore.google.com/detail/gofullpage-full-page-scre/fdpohaocaechififmbbbbbknoalclacl)

### Gemini Reference Link
- **Official Website:** [Google AI Studio](https://aistudio.google.com/prompts/new_chat)

### Documentation & Diff Tools
- **Diffoscope:** [try.diffoscope.org](https://try.diffoscope.org/)
- **Diffnow:** [diffnow.com/compare-files](https://www.diffnow.com/compare-files)
- **SodaPDF:** [sodapdf.com/pdf-tools/html-to-pdf](https://www.sodapdf.com/pdf-tools/html-to-pdf/)

### Alternative Extension: FireShot
- **Official Website:** [getfireshot.com](https://getfireshot.com/)
- **Chrome Web Store:** [FireShot on Chrome Web Store](https://chromewebstore.google.com/detail/take-webpage-screenshots/mcbpblocgmgfnpjjppndjkmgjaogfceg)

---

## Update: Built-In Chrome DevTools Full-Page Capture

*(Added August 28, 2025)*

Google Chrome's built-in **Developer Tools** includes a native full-page screenshot command without needing any extension:

1. **Open Developer Tools:** Press `Ctrl+Shift+I` (Windows/Linux) or `Cmd+Option+I` (macOS).
2. **Open the Command Menu:** Press `Ctrl+Shift+P` (Windows/Linux) or `Cmd+Shift+P` (macOS).
3. **Run the Command:** Type `screenshot` and choose **Capture full size screenshot** to save the entire page as a PNG.

---

## Download Source Files

| File | Description | Link |
|---|---|---|
| `8.5_0---extended-by-me.zip` | Modified GoFullPage MV3 build with AI Studio integration (~1.7 MB) | [Download](/downloads/one-click-screenshot-to-ai-extension/8.5_0---extended-by-me.zip) |
| `8.5_0---original.zip` | Unmodified GoFullPage v8.5 baseline extension (~1.7 MB) | [Download](/downloads/one-click-screenshot-to-ai-extension/8.5_0---original.zip) |
| `custom_extension.zip` | Minimalist single-purpose screenshot extension built from scratch | [Download](/downloads/one-click-screenshot-to-ai-extension/custom_extension.zip) |
| `changes.pdf` | File tree diff overview between original and modified extension | [Open PDF](/downloads/one-click-screenshot-to-ai-extension/changes.pdf) |
| `diff.pdf` | Line-by-line deep diff PDF report | [Open PDF](/downloads/one-click-screenshot-to-ai-extension/diff.pdf) |
| `index.html` | Interactive Diffoscope HTML report | [Open HTML](/downloads/one-click-screenshot-to-ai-extension/index.html) |

<a href="/downloads/one-click-screenshot-to-ai-extension/8.5_0---extended-by-me.zip" download class="download-cta">Download 8.5_0---extended-by-me.zip</a>
