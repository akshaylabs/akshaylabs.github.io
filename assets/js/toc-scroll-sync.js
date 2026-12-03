/* Active-section tracking and automatic scroll sync for fixed #has-TableOfContents sidebar */
(() => {
    function initTocScrollSync() {
        const toc = document.getElementById('has-TableOfContents');
        const content = document.getElementById('content');
        if (!toc || !content) return;

        const links = Array.from(toc.querySelectorAll('nav[role="doc-toc"] a[href^="#"]'));
        if (!links.length) return;

        const pairs = links
            .map((link) => {
                const rawHash = link.getAttribute('href').slice(1);
                let id = rawHash;
                try {
                    id = decodeURIComponent(rawHash);
                } catch (_) {}
                const heading = document.getElementById(id);
                return heading ? { id, link, heading } : null;
            })
            .filter(Boolean);

        if (!pairs.length) return;

        const excludeEl = document.getElementById('exclude');
        let isHovering = false;
        let manualPauseUntil = 0;
        let currentActive = null;
        let rafId = 0;

        function isFixedSidebar() {
            const fixed = Boolean(document.getElementById('tocSty')) || getComputedStyle(toc).position === 'fixed';
            toc.dataset.fixedToc = fixed ? 'true' : 'false';
            return fixed;
        }

        function clampAboveFooter() {
            if (!isFixedSidebar()) {
                toc.style.removeProperty('max-height');
                toc.style.opacity = '';
                toc.style.pointerEvents = '';
                return;
            }
            if (document.body.classList.contains('focus')) {
                toc.style.opacity = '';
                toc.style.pointerEvents = '';
                const focusEl = document.getElementById('focusMode');
                if (focusEl) {
                    const tocTop = toc.getBoundingClientRect().top;
                    const focusTop = focusEl.getBoundingClientRect().top;
                    const available = Math.max(120, Math.floor(focusTop - tocTop - 12));
                    toc.style.maxHeight = `${available}px`;
                } else {
                    toc.style.removeProperty('max-height');
                }
                return;
            }
            if (!excludeEl) {
                toc.style.removeProperty('max-height');
                toc.style.opacity = '';
                toc.style.pointerEvents = '';
                return;
            }
            const exTop = excludeEl.getBoundingClientRect().top;
            if (exTop >= window.innerHeight) {
                toc.style.removeProperty('max-height');
                toc.style.opacity = '';
                toc.style.pointerEvents = '';
                return;
            }
            const tocTop = toc.getBoundingClientRect().top;
            const available = Math.floor(exTop - tocTop - 16);
            if (available <= 80) {
                toc.style.maxHeight = '0px';
                toc.style.opacity = '0';
                toc.style.pointerEvents = 'none';
            } else {
                toc.style.maxHeight = `${available}px`;
                toc.style.opacity = '';
                toc.style.pointerEvents = '';
            }
        }

        function syncTocScroll(pair) {
            if (!pair || !isFixedSidebar()) return;
            if (isHovering || Date.now() < manualPauseUntil) return;
            if (toc.scrollHeight <= toc.clientHeight + 4) return;

            const tocRect = toc.getBoundingClientRect();
            const linkRect = pair.link.getBoundingClientRect();
            const linkOffset = linkRect.top - tocRect.top + toc.scrollTop;
            const maxScroll = Math.max(0, toc.scrollHeight - toc.clientHeight);
            const targetTop = Math.min(maxScroll, Math.max(0, linkOffset - toc.clientHeight * 0.38));

            if (Math.abs(targetTop - toc.scrollTop) > 10) {
                toc.scrollTo({ top: targetTop, behavior: 'smooth' });
            }
        }

        function updateActive() {
            rafId = 0;
            isFixedSidebar();
            clampAboveFooter();

            const triggerY = Math.min(180, window.innerHeight * 0.25);
            let active = pairs[0];

            for (let i = 0; i < pairs.length; i++) {
                if (!pairs[i].heading || !pairs[i].heading.isConnected) {
                    pairs[i].heading = document.getElementById(pairs[i].id);
                }
                if (!pairs[i].heading) continue;
                const top = pairs[i].heading.getBoundingClientRect().top;
                if (top <= triggerY) {
                    active = pairs[i];
                } else {
                    break;
                }
            }

            // Highlight final section when user reaches the bottom of the document
            if (window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 4) {
                active = pairs[pairs.length - 1];
            }

            if (active !== currentActive) {
                currentActive = active;
                for (let i = 0; i < pairs.length; i++) {
                    const isMatch = pairs[i] === active;
                    pairs[i].link.classList.toggle('toc-active', isMatch);
                }
                syncTocScroll(active);
            }
        }

        function scheduleUpdate() {
            if (!rafId) {
                rafId = window.requestAnimationFrame(updateActive);
            }
        }

        toc.addEventListener('mouseenter', () => {
            isHovering = true;
        });
        toc.addEventListener('mouseleave', () => {
            isHovering = false;
            manualPauseUntil = 0;
        });
        toc.addEventListener('wheel', () => {
            manualPauseUntil = Date.now() + 2000;
        }, { passive: true });
        toc.addEventListener('touchstart', () => {
            manualPauseUntil = Date.now() + 2000;
        }, { passive: true });

        links.forEach((link) => {
            link.addEventListener('click', () => {
                manualPauseUntil = 0;
                isHovering = false;
                window.setTimeout(scheduleUpdate, 60);
            });
        });

        window.addEventListener('scroll', scheduleUpdate, { passive: true });
        window.addEventListener('resize', scheduleUpdate, { passive: true });
        window.addEventListener('bionread:toggle', scheduleUpdate);
        toc.addEventListener('transitionend', (e) => {
            if (e.target === toc && (e.propertyName === 'top' || e.propertyName === 'height')) {
                syncTocScroll(currentActive);
            }
        });

        updateActive();
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initTocScrollSync);
    } else {
        initTocScrollSync();
    }
})();
