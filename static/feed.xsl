<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:atom="http://www.w3.org/2005/Atom"
  xmlns:dc="http://purl.org/dc/elements/1.1/">
  <xsl:output method="html" encoding="UTF-8" indent="yes"/>
  <xsl:template match="/">
    <html lang="en">
      <head>
        <title><xsl:value-of select="/rss/channel/title"/> — RSS Feed</title>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Crimson+Pro:ital,wght@0,400;0,600;1,400;1,600&amp;family=Inter:wght@400;500;600;700&amp;display=swap"/>
        <style>
          :root {
            --bg: #f9f9f9;
            --fg: #111111;
            --mid: #545454;
            --ac: #03b;
            --g18s: #80808022;
            --border: 1pt solid var(--g18s);
            --sf: "Inter", system-ui, -apple-system, sans-serif;
            --rm: "Crimson Pro", Georgia, serif;
          }
          @media (prefers-color-scheme: dark) {
            :root {
              --bg: #111111;
              --fg: #f9f9f9;
              --mid: #9e9e9e;
              --ac: #fa0;
            }
          }
          body[data-scheme="light"] {
            --bg: #f9f9f9;
            --fg: #111111;
            --mid: #545454;
            --ac: #03b;
          }
          body[data-scheme="dark"] {
            --bg: #111111;
            --fg: #f9f9f9;
            --mid: #9e9e9e;
            --ac: #fa0;
          }
          body[data-scheme="light"][data-contrast="less"] {
            --bg: #e7e2e2;
            --fg: #13253d;
            --mid: #444850;
            --ac: #03b;
          }
          body[data-scheme="dark"][data-contrast="less"] {
            --bg: #13253d;
            --fg: #e7e2e2;
            --mid: #acafb9;
            --ac: #fa0;
          }
          body[data-scheme="light"][data-contrast="more"] {
            --bg: #ffffff;
            --fg: #000000;
            --mid: #595959;
            --ac: #03b;
          }
          body[data-scheme="dark"][data-contrast="more"] {
            --bg: #000000;
            --fg: #ffffff;
            --mid: #969696;
            --ac: #fa0;
          }
          * { box-sizing: border-box; }
          body {
            margin: 0;
            min-height: 100vh;
            background: var(--bg);
            color: var(--fg);
            font-family: var(--sf);
            font-size: 14px;
            line-height: 1.55;
            position: relative;
          }
          body[data-contrast="less"]::before {
            content: "";
            position: fixed;
            inset: 0;
            z-index: -1;
            pointer-events: none;
            background-image:
              radial-gradient(at 50% 40%, var(--bg) 0, transparent 50%),
              radial-gradient(at 68% 62%, var(--bg) 0, transparent 50%),
              radial-gradient(at 62% 38%, hsla(226, 96%, 52%, 0.5) 0, transparent 50%),
              radial-gradient(at 35% 70%, hsla(246, 31%, 58%, 0.5) 0, transparent 50%),
              radial-gradient(at 90% 85%, hsla(343, 77%, 69%, 0.3) 0, transparent 50%);
          }
          a {
            color: var(--ac);
            text-decoration: none;
            border-bottom: 1.5px solid transparent;
            transition: border-color 150ms ease;
          }
          a:hover {
            border-bottom-color: var(--ac);
          }
          header.top-bar {
            position: sticky;
            top: 0;
            z-index: 10;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            padding: 0.9rem 2rem;
            background: var(--bg);
            border-bottom: var(--border);
          }
          body[data-contrast="less"] header.top-bar {
            background: #fff1;
            border: 1.15ex solid #fff2;
            border-radius: 3ex;
            box-shadow: inset 0 0 1ex #8882;
            -webkit-backdrop-filter: blur(1em);
                    backdrop-filter: blur(1em);
            clip-path: inset(1ex round 1em);
            padding: 1.15rem 2rem;
          }
          .brand {
            font-family: var(--sf);
            font-size: 1.35rem;
            font-weight: 600;
            letter-spacing: 0.14em;
            text-transform: uppercase;
            color: var(--fg);
            border-bottom: none;
          }
          .brand:hover {
            border-bottom: none;
            color: var(--ac);
          }
          nav.top-nav {
            display: flex;
            flex-wrap: wrap;
            gap: 1.25rem;
            align-items: center;
            font-size: 0.92rem;
          }
          nav.top-nav a {
            color: var(--fg);
          }
          main {
            max-width: 58rem;
            margin: 0 auto;
            padding: 2rem 1.25rem 4rem;
          }
          .rss-callout {
            background: rgba(128, 128, 128, 0.06);
            border-left: 3px solid var(--ac);
            border-radius: 0 0.5rem 0.5rem 0;
            padding: 0.9rem 1.2rem;
            margin-bottom: 2rem;
            font-size: 0.92rem;
          }
          .rss-controls {
            display: flex;
            flex-wrap: wrap;
            gap: 0.65rem;
            align-items: center;
            margin-top: 0.65rem;
          }
          code.feed-url {
            font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
            font-size: 0.84rem;
            background: rgba(128, 128, 128, 0.14);
            padding: 0.3rem 0.6rem;
            border-radius: 0.35rem;
            word-break: break-all;
          }
          button.copy-btn {
            background: var(--ac);
            color: var(--bg);
            border: none;
            border-radius: 999px;
            padding: 0.38rem 0.9rem;
            font-family: var(--sf);
            font-weight: 600;
            font-size: 0.82rem;
            cursor: pointer;
          }
          button.copy-btn:hover {
            opacity: 0.88;
          }
          .hero-head {
            margin-bottom: 1.75rem;
            padding-bottom: 1rem;
            border-bottom: var(--border);
          }
          .hero-head h1 {
            margin: 0 0 0.35rem;
            font-family: var(--sf);
            font-size: 1.65rem;
            font-weight: 700;
            letter-spacing: 0.04em;
            text-transform: uppercase;
          }
          .hero-head p {
            margin: 0.25rem 0;
            color: var(--mid);
          }
          article.feed-item {
            border: 1px solid rgba(128, 128, 128, 0.16);
            border-radius: 0.35rem;
            padding: 1.15rem 1.25rem;
            background: rgba(128, 128, 128, 0.02);
          }
          article.feed-item h2 {
            margin: 0.35rem 0 0.5rem;
            font-family: var(--rm);
            font-style: italic;
            font-weight: 600;
            font-size: 1.55rem;
            line-height: 1.25;
          }
          article.feed-item h2 a {
            color: var(--fg);
          }
          article.feed-item h2 a:hover {
            color: var(--ac);
          }
          .meta {
            display: flex;
            flex-wrap: wrap;
            gap: 0.45rem 0.75rem;
            align-items: center;
            font-size: 0.82rem;
            color: var(--mid);
          }
          .cats {
            display: flex;
            flex-wrap: wrap;
            gap: 0.35rem;
            margin-top: 0.75rem;
          }
          .tag {
            background: rgba(128, 128, 128, 0.14);
            color: var(--fg);
            padding: 0.18rem 0.6rem;
            border-radius: 999px;
            font-size: 0.78rem;
          }
          .desc {
            margin: 0;
            font-family: var(--rm);
            font-size: 1.05rem;
            line-height: 1.55;
            color: var(--fg);
            opacity: 0.88;
          }
          .ldots {
            text-align: center;
            color: var(--mid);
            opacity: 0.45;
            font-size: 1.8rem;
            line-height: 1;
            margin: 0.65rem 0;
            user-select: none;
          }
          footer.site-foot {
            max-width: 58rem;
            margin: 0 auto 2rem;
            padding: 1.25rem;
            text-align: center;
            color: var(--mid);
            font-size: 0.85rem;
            border-top: var(--border);
          }
        </style>
      </head>
      <body>
        <script>
          (function () {
            try {
              var s = localStorage.getItem('scheme');
              var c = localStorage.getItem('contrast');
              if (!s) s = (window.matchMedia &amp;&amp; window.matchMedia('(prefers-color-scheme: dark)').matches) ? 'dark' : 'light';
              if (!c) c = 'default';
              document.body.dataset.scheme = s;
              document.body.dataset.contrast = c;
            } catch (e) {}
          })();
        </script>
        <header class="top-bar">
          <a class="brand" href="{/rss/channel/link}"><xsl:value-of select="/rss/channel/title"/></a>
          <nav class="top-nav" aria-label="Site navigation">
            <a href="{/rss/channel/link}post/">Posts</a>
            <a href="{/rss/channel/link}categories/">Categories</a>
            <a href="{/rss/channel/link}series/">Series</a>
            <a href="{/rss/channel/link}">Home</a>
          </nav>
        </header>

        <main>
          <div class="rss-callout">
            <strong>RSS 2.0 Web Feed</strong> — Formatted as structured XML for feed readers (Feedly, NetNewsWire, Reeder, Thunderbird). Copy the feed URL below to subscribe.
            <div class="rss-controls">
              <code class="feed-url"><xsl:value-of select="/rss/channel/atom:link[@rel='self']/@href"/></code>
              <button class="copy-btn" type="button" onclick="if (navigator.clipboard) navigator.clipboard.writeText(window.location.href).then(() =&gt; (this.textContent = 'Copied!'))">Copy Feed URL</button>
              <a href="{/rss/channel/link}">&#8592; Back to Blog</a>
            </div>
          </div>

          <section class="hero-head">
            <h1><xsl:value-of select="/rss/channel/title"/> — Feed</h1>
            <p><xsl:value-of select="/rss/channel/description"/></p>
            <p><small>Last updated: <xsl:value-of select="/rss/channel/lastBuildDate"/> &#183; <xsl:value-of select="count(/rss/channel/item)"/> articles</small></p>
          </section>

          <section aria-label="Feed entries">
            <xsl:for-each select="/rss/channel/item">
              <xsl:if test="position() &gt; 1">
                <div class="ldots" aria-hidden="true">&#8230;</div>
              </xsl:if>
              <article class="feed-item">
                <div class="meta">
                  <xsl:if test="dc:creator">
                    <span><xsl:value-of select="dc:creator"/></span>
                    <span>&#183;</span>
                  </xsl:if>
                  <time><xsl:value-of select="pubDate"/></time>
                </div>
                <h2>
                  <a href="{link}"><xsl:value-of select="title"/></a>
                </h2>
                <p class="desc"><xsl:value-of select="description"/></p>
                <xsl:if test="category">
                  <div class="cats">
                    <xsl:for-each select="category">
                      <span class="tag"><xsl:value-of select="."/></span>
                    </xsl:for-each>
                  </div>
                </xsl:if>
              </article>
            </xsl:for-each>
          </section>
        </main>

        <footer class="site-foot">
          <xsl:value-of select="/rss/channel/copyright"/> &#183; <a href="{/rss/channel/link}">Akshay's Lab</a>
        </footer>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
