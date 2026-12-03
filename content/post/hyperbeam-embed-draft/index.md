---
title: "Hyperbeam Virtual Browser Embed"
date: 2024-12-03T00:00:00+05:30
description: "Draft experiment embedding a collaborative Hyperbeam virtual browser session."
author: "Akshay Pratap Singh"
type: "post"
draft: true
categories: ["Web & Extensions"]
series: ["Cloud & Remote Dev Environments"]
stage: "seedling"
tags: ["hyperbeam", "virtual-browser", "iframe"]
alt: "Hyperbeam collaborative browser embed draft"
---

Draft embed preserved from the archived blog's `pending/` folder (session token redacted — supply an active Hyperbeam session URL + token before publishing).

## Embed Snippet

```html
<div id="container" style="width: 100%; aspect-ratio: 16 / 9; position: relative;"></div>

<script type="module">
  import Hyperbeam from 'https://unpkg.com/@hyperbeam/web@latest/dist/index.js';

  const container = document.getElementById('container');
  const embedURL = "https://<session-subdomain>.hyperbeam.com/<session-id>?token=<YOUR_TOKEN>";

  async function initHyperbeam() {
    const hb = await Hyperbeam(container, embedURL);
    return hb;
  }

  initHyperbeam();
</script>
```
