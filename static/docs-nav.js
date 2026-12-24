// Both disclosures work without scripting. Expand them when there is
// room for a separate column, leaving the reader in control otherwise.
(function () {
    const nav = document.querySelector('.manual-nav');
    const drawer = nav.querySelector('.nav-drawer');
    const list = nav.querySelector('.nav-groups');
    const toc = document.querySelector('.manual-toc .toc');
    const active = nav.querySelector('[aria-current="page"]');
    const initial = nav.querySelector('.nav-group[open]');
    const filter = nav.querySelector('.nav-filter');
    const sidebar = matchMedia('(min-width: 68rem)');
    const contents = matchMedia('(min-width: 84rem)');

    function showSidebar() {
        drawer.open = sidebar.matches;
        if (drawer.open && active) {
            // Scroll only the sidebar. The window may be at a section link.
            const bottom = Math.min(list.getBoundingClientRect().bottom, innerHeight);
            list.scrollTop += Math.max(0, active.getBoundingClientRect().bottom - bottom + 4);
        }
    }

    filter.hidden = false;
    showSidebar();
    sidebar.addEventListener('change', showSidebar);
    if (toc) {
        toc.open = contents.matches;
        contents.addEventListener('change', () => { toc.open = contents.matches; });
    }

    const groups = nav.querySelectorAll('.nav-group');
    filter.addEventListener('input', () => {
        const query = filter.value.trim().toLowerCase();
        list.scrollTop = 0;
        for (const group of groups) {
            let matches = 0;
            for (const item of group.querySelectorAll('li')) {
                item.hidden = !item.textContent.toLowerCase().includes(query);
                if (!item.hidden) matches++;
            }
            group.hidden = !matches;
            group.open = query ? matches > 0 : group === initial;
        }
    });
})();
