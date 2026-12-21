// The full alphabetical index remains usable without scripting.
const filter = document.querySelector('#filter');
const input = filter.querySelector('input');
const sections = document.querySelectorAll('#directives section');

function showMatches() {
    const query = input.value.trim().toLowerCase();
    let count = 0;
    for (const section of sections) {
        const before = count;
        for (const item of section.querySelectorAll('li')) {
            item.hidden = !item.textContent.toLowerCase().includes(query);
            if (!item.hidden) count++;
        }
        section.hidden = count === before;
        const letter = section.querySelector('h2').id;
        document.querySelector('.letters a[href="#' + letter + '"]').hidden = section.hidden;
    }
    filter.querySelector('[role=status]').textContent =
        count === 1 ? '1 definition' : count + ' definitions';
}

filter.hidden = false;
input.addEventListener('input', showMatches);
filter.addEventListener('submit', event => event.preventDefault());
filter.addEventListener('reset', () => {
    input.value = '';
    showMatches();
    input.focus();
});
window.addEventListener('pageshow', showMatches);
