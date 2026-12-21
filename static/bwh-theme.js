// BlueWorldHosting-style Paper (light) / Phosphor (dark) & 4K width switches.
(function () {
    const wrap = document.getElementById('bwh-switches');
    const themeBtn = document.getElementById('bwh-theme');
    const widthBtn = document.getElementById('bwh-width');
    if (!wrap || !themeBtn || !widthBtn) return;
    const root = document.documentElement;
    const modes = ['auto', 'dark', 'light'];

    function sync() {
        const t = root.dataset.theme || 'auto';
        const labels = { auto: '[Auto]', dark: '[Phosphor]', light: '[Paper]' };
        themeBtn.textContent = labels[t] || '[Auto]';
        const w = root.dataset.width === 'wide';
        widthBtn.textContent = w ? '[Wide]' : '[104ch]';
    }

    themeBtn.addEventListener('click', () => {
        const cur = root.dataset.theme || 'auto';
        const next = modes[(modes.indexOf(cur) + 1) % modes.length];
        if (next === 'auto') {
            delete root.dataset.theme;
            try { localStorage.removeItem('inn-bwh-theme'); } catch {}
        } else {
            root.dataset.theme = next;
            try { localStorage.setItem('inn-bwh-theme', next); } catch {}
        }
        sync();
    });

    widthBtn.addEventListener('click', () => {
        const nextWide = root.dataset.width !== 'wide';
        if (nextWide) root.dataset.width = 'wide';
        else delete root.dataset.width;
        try { localStorage.setItem('inn-bwh-width', nextWide ? 'wide' : '104ch'); } catch {}
        sync();
    });

    wrap.hidden = false;
    sync();
})();
