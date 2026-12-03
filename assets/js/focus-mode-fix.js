/* Focus Mode & BionRead UI/scroll/focus enhancements */
(() => {
    function initUiFixes() {
        const focusCheckbox = document.getElementById('defocusAuxElement');
        const focusBtn = document.getElementById('focusModeButton');

        if (focusCheckbox) {
            focusCheckbox.removeAttribute('onclick');

            if (focusBtn && !focusBtn.querySelector('.focus-label')) {
                const labelText = (focusBtn.getAttribute('aria-label') || focusBtn.textContent.replace('⦿', '') || 'Focus Mode').trim();
                const icon = document.createElement('span');
                icon.className = 'focus-icon';
                icon.setAttribute('aria-hidden', 'true');
                icon.textContent = '\u29BF';
                const label = document.createElement('span');
                label.className = 'focus-label';
                label.textContent = labelText;
                focusBtn.replaceChildren(icon, label);
            }

            const focusWrap = document.getElementById('focusMode');
            const siteFooter = document.querySelector('body > footer');

            const syncFocusPillPosition = () => {
                if (!focusWrap) return;
                if (!document.body.classList.contains('focus')) {
                    focusWrap.style.removeProperty('bottom');
                    return;
                }
                const footerOverlap = siteFooter
                    ? Math.max(0, window.innerHeight - siteFooter.getBoundingClientRect().top)
                    : 0;
                const bottomPx = Math.round(footerOverlap + 12);
                focusWrap.style.setProperty('bottom', `${bottomPx}px`, 'important');
            };

            const syncFocusState = () => {
                document.body.classList.toggle('focus', focusCheckbox.checked);
                syncFocusPillPosition();
                window.dispatchEvent(new Event('resize'));
            };

            window.addEventListener('scroll', syncFocusPillPosition, { passive: true });
            window.addEventListener('resize', syncFocusPillPosition, { passive: true });

            if (focusBtn) {
                focusBtn.addEventListener('click', (e) => {
                    e.preventDefault();
                    const x = window.scrollX;
                    const y = window.scrollY;
                    focusCheckbox.checked = !focusCheckbox.checked;
                    syncFocusState();
                    focusCheckbox.blur();
                    window.scrollTo(x, y);
                });
            }

            focusCheckbox.addEventListener('change', syncFocusState);
            syncFocusState();
        }

        // Prevent BionRead from scrolling the page or leaving :focus stuck yellow after disabling
        const bionSwitch = document.getElementById('bionReadSwitch');
        const bionButton = document.getElementById('bionReadButton');
        const origBionRead = typeof window.bionRead === 'function' ? window.bionRead : null;

        if (origBionRead) {
            window.bionRead = function patchedBionRead() {
                const x = window.scrollX;
                const y = window.scrollY;
                const res = origBionRead.apply(this, arguments);
                if (bionSwitch && !bionSwitch.checked) {
                    bionSwitch.blur();
                }
                window.scrollTo(x, y);
                window.requestAnimationFrame(() => window.scrollTo(x, y));
                window.dispatchEvent(new Event('bionread:toggle'));
                return res;
            };
        }

        if (bionSwitch && bionButton) {
            bionButton.addEventListener('click', (e) => {
                e.preventDefault();
                const x = window.scrollX;
                const y = window.scrollY;
                bionSwitch.checked = !bionSwitch.checked;
                if (typeof window.bionRead === 'function') {
                    window.bionRead();
                } else {
                    bionSwitch.dispatchEvent(new Event('change'));
                }
                bionSwitch.blur();
                window.scrollTo(x, y);
                window.requestAnimationFrame(() => window.scrollTo(x, y));
            });
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initUiFixes);
    } else {
        initUiFixes();
    }
})();
