// Auto-enable full-width layout on 4K / wide screens, with persistent
// localStorage switches for width, light/dark theme, and color palette.
(function () {
    const root = document.documentElement;
    const widthBtn = document.getElementById('width-flip');
    const themeBtn = document.getElementById('theme-flip');
    const palSelect = document.getElementById('palette-flip');
    const WIDTH_KEY = 'inn-width';
    const THEME_KEY = 'inn-theme';
    const PAL_KEY = 'inn-palette';
    const themes = ['auto', 'light', 'dark'];

    function detectWide() {
        return window.screen.width >= 2560 || window.innerWidth >= 1920;
    }

    function getSaved(key) {
        try { return localStorage.getItem(key); } catch { return null; }
    }

    function renderWidth() {
        if (!widthBtn) return;
        const saved = getSaved(WIDTH_KEY);
        const wide = root.dataset.width === 'wide';
        widthBtn.textContent = wide ? '↔ Wide' : '↔ Centered';
        widthBtn.setAttribute('aria-pressed', String(wide));
        widthBtn.title = (saved ? 'Saved preference' : 'Auto-detected for ' + window.screen.width + 'px display')
            + ' — click to switch to ' + (wide ? 'centered (72rem)' : 'full-width');
    }

    function renderTheme() {
        if (!themeBtn) return;
        const cur = root.dataset.theme || 'auto';
        const labels = { auto: '◐ Auto', light: '☀ Light', dark: '☾ Dark' };
        themeBtn.textContent = labels[cur] || '◐ Auto';
        themeBtn.setAttribute('aria-pressed', String(cur !== 'auto'));
        themeBtn.title = 'Theme: ' + cur + ' — click to cycle Auto / Light / Dark';
    }

    if (widthBtn) {
        widthBtn.addEventListener('click', () => {
            const nextWide = root.dataset.width !== 'wide';
            if (nextWide) root.dataset.width = 'wide';
            else delete root.dataset.width;
            try { localStorage.setItem(WIDTH_KEY, nextWide ? 'wide' : 'centered'); } catch {}
            renderWidth();
        });
        window.addEventListener('resize', () => {
            if (getSaved(WIDTH_KEY)) return;
            if (detectWide()) root.dataset.width = 'wide';
            else delete root.dataset.width;
            renderWidth();
        });
        widthBtn.hidden = false;
        renderWidth();
    }

    if (themeBtn) {
        themeBtn.addEventListener('click', () => {
            const cur = root.dataset.theme || 'auto';
            const next = themes[(themes.indexOf(cur) + 1) % themes.length];
            if (next === 'auto') {
                delete root.dataset.theme;
                try { localStorage.removeItem(THEME_KEY); } catch {}
            } else {
                root.dataset.theme = next;
                try { localStorage.setItem(THEME_KEY, next); } catch {}
            }
            renderTheme();
        });
        themeBtn.hidden = false;
        renderTheme();
    }

    if (palSelect) {
        const cur = root.dataset.palette || 'classic';
        palSelect.value = cur;
        palSelect.addEventListener('change', () => {
            const val = palSelect.value;
            if (val === 'classic') {
                delete root.dataset.palette;
                try { localStorage.removeItem(PAL_KEY); } catch {}
            } else {
                root.dataset.palette = val;
                try { localStorage.setItem(PAL_KEY, val); } catch {}
            }
        });
        palSelect.hidden = false;
    }
})();
