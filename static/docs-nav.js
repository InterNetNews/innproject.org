// Progressive enhancement for the manual sidebar and TOC rails.
// Without JavaScript, all manual navigation and contents stay accessible via <details>.
(function () {
    const drawer = document.querySelector('.nav-drawer');
    const toc = document.querySelector('.manual-toc .toc');
    const filter = document.querySelector('.nav-filter');
    const groups = Array.from(document.querySelectorAll('.nav-group'));

    if (drawer && window.matchMedia('(max-width: 68rem)').matches) {
        drawer.open = false;
    }
    if (toc && window.matchMedia('(min-width: 84rem)').matches) {
        toc.open = true;
    }

    const active = document.querySelector('.manual-nav [aria-current="page"]');
    if (active && drawer && drawer.open && window.matchMedia('(min-width: 68.01rem)').matches) {
        active.scrollIntoView({ block: 'nearest' });
    }

    if (!filter || !groups.length) return;
    filter.hidden = false;
    const initialOpen = groups.map(g => g.open);

    filter.addEventListener('input', () => {
        const q = filter.value.trim().toLowerCase();
        groups.forEach((group, i) => {
            let matches = 0;
            for (const li of group.querySelectorAll('li')) {
                const hit = !q || li.textContent.toLowerCase().includes(q);
                li.hidden = !hit;
                if (hit) matches++;
            }
            group.hidden = Boolean(q && !matches);
            group.open = q ? matches > 0 : initialOpen[i];
        });
    });

    document.addEventListener('keydown', event => {
        if (event.key !== '/' || event.ctrlKey || event.metaKey || event.altKey) return;
        const tag = document.activeElement && document.activeElement.tagName;
        if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
        event.preventDefault();
        if (drawer) drawer.open = true;
        filter.focus();
        filter.select();
    });
})();
