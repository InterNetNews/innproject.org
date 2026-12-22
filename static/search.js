// The manuals and their indexes work without JavaScript. Load the full text
// of just one edition, and only when the reader submits a query.
const form = document.querySelector('form[role=search]');
const field = form.querySelector('input');
const statusLine = form.querySelector('[role=status]');
const list = form.querySelector('ol');
const direct = form.querySelector('.direct');
let documents;
let request = 0;

// Accept both Unix command syntax and printed manual references.
function normalize(query) {
    const command = query.match(/^man\s+(?:([1-9]\w*)\s+)?([\w.:-]+)$/);
    if (command) {
        return command[1] ? command[2] + '(' + command[1] + ')' : command[2];
    }
    return query;
}

async function search() {
    const current = ++request;
    const query = normalize(field.value.trim().toLowerCase());
    direct.hidden = true;
    direct.replaceChildren();
    list.replaceChildren();
    statusLine.textContent = '';
    if (!query) return;
    statusLine.textContent = 'Searching…';
    try {
        documents ??= fetch(form.dataset.index).then(response => {
            if (!response.ok) throw new Error(response.status);
            return response.json();
        });
        const matches = [];
        const indexData = await documents;
        if (current !== request) return;
        for (const [name, path, text, terms] of indexData) {
            const index = text.toLowerCase().indexOf(query);
            const heading = name.toLowerCase();
            const title = heading.includes(query);
            const contributed = path.startsWith('contrib/');
            const manual = (path.startsWith('man/') || contributed) &&
                (heading === query || heading.replace(/\(\w+\)$/, '') === query);
            const term = terms.find(t => t.split(':')[0].toLowerCase() === query);
            if (index < 0 && !title && !term) continue;
            const start = Math.max(0, index - 60);
            const link = document.createElement('a');
            link.href = form.dataset.edition + path;
            link.textContent = name;
            if (manual) {
                if (direct.hidden) {
                    direct.append(contributed ? 'Contributed software' : 'Manual page');
                }
                direct.append(' ', link);
                direct.hidden = false;
                continue;
            }
            if (term) {
                link.hash = term;
                link.append(' / ' + term.split(':')[0]);
            }
            const item = document.createElement('li');
            item.append(link, ' — ', start ? '…' : '', text.slice(start, start + 175), '…');
            matches.push({ score: title ? 2 : term ? 1 : 0, item });
        }
        matches.sort((a, b) => b.score - a.score);
        list.append(...matches.map(match => match.item));
        const count = matches.length;
        const label = direct.hidden ? 'result' : 'other result';
        statusLine.textContent = count + ' ' + label + (count === 1 ? '' : 's');
    } catch {
        if (current !== request) return;
        documents = undefined;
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
