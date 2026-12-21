// Keep a manual's section, parameter or FAQ number when changing editions.
// Plain links still work without JavaScript and when the whole page is new.
function updateEditionLinks() {
    const target = document.querySelector(':target');
    const fragment = target && !target.closest('.manual') ? '' : location.hash;
    for (const link of document.querySelectorAll('.editions a, a.same-page')) {
        link.hash = fragment;
    }
    document.getElementById('missing-section').hidden = !location.hash || !!target;
}

window.addEventListener('pageshow', updateEditionLinks);
window.addEventListener('hashchange', updateEditionLinks);
