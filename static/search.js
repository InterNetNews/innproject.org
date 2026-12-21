// The manuals and their indexes work without JavaScript. Load the full text
// of just one edition, and only when the reader submits a query.
const form = document.querySelector('form[role=search]');
const field = form.querySelector('input');
const statusLine = form.querySelector('[role=status]');
const list = form.querySelector('ol');
let documents;
let request = 0;

async function search() {
    const current = ++request;
    const query = field.value.trim().toLowerCase();
    list.replaceChildren();
    statusLine.textContent = '';
    if (!query) return;
    statusLine.textContent = 'Searching…';
    try {
        documents ??= fetch(form.dataset.index).then(response => response.json());
        const matches = [];
        const indexData = await documents;
        if (current !== request) return;
        for (const [name, path, text, terms] of indexData) {
            const index = text.toLowerCase().indexOf(query);
            const title = name.toLowerCase().includes(query);
            const term = terms.find(t => t.toLowerCase() === query);
            if (index < 0 && !title && !term) continue;
            const start = Math.max(0, index - 60);
            const item = document.createElement('li');
            const link = document.createElement('a');
            link.href = form.dataset.edition + path + (term ? '#' + term : '');
            link.textContent = term ? name + ' / ' + term : name;
            item.append(link, ' — ', start ? '…' : '', text.slice(start, start + 175), '…');
            matches.push({ score: title ? 2 : term ? 1 : 0, item });
        }
        matches.sort((a, b) => b.score - a.score);
        list.append(...matches.map(match => match.item));
        statusLine.textContent = matches.length === 1 ? '1 document' : matches.length + ' documents';
    } catch {
        documents = undefined;
        if (current !== request) return;
        statusLine.textContent = 'Unable to load the index. Browse the manuals below or retry.';
    }
}

form.hidden = false;
form.addEventListener('submit', event => {
    event.preventDefault();
    search();
});
field.addEventListener('input', () => {
    if (!field.value) search();
});
