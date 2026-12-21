// Compare the two selected indexes locally. Only the mappings cited on the
// page can turn a pair of missing and new names into a rename.
const form = document.querySelector('#compare');
const results = document.querySelector('#changes');
const root = form.dataset.root;
const versions = Array.from(form.elements.to.options, option => option.value);
const params = new URLSearchParams(location.search);

function link(path, label) {
    const anchor = document.createElement('a');
    anchor.href = root + 'docs/' + path;
    anchor.textContent = label;
    return anchor;
}

function identity(file, name, scope) {
    return [file, name, scope].join('/');
}

async function load(version) {
    const response = await fetch(root + 'search/config/' + version + '.json');
    if (!response.ok) throw new Error(response.status);
    const entries = new Map();
    for (const row of Object.values(await response.json()).flat()) {
        const key = identity(row.file, row.name, row.scope);
        entries.set(key, row);
    }
    return entries;
}

function definition(version, item) {
    const anchor = link(version + '/' + item.href, item.name);
    const group = item.scope ? ' (' + item.scope + ')' : '';
    const text = document.createElement('span');
    text.append(anchor, ' in ' + item.file + group);
    return text;
}

function section(title, entries) {
    if (!entries.length) return;
    const heading = document.createElement('h2');
    heading.textContent = title + ' (' + entries.length + ')';
    const list = document.createElement('ul');
    for (const entry of entries) {
        const li = document.createElement('li');
        li.append(entry);
        list.append(li);
    }
    results.append(heading, list);
}

function matchRenames(before, after, from, to) {
    const changes = [];
    for (const rule of document.querySelectorAll('#renames [data-before]')) {
        const names = Array.from(rule.querySelectorAll('[data-old]'), li => li.dataset);
        for (const [key, old] of before) {
            const forward = old.file === rule.dataset.before;
            if (!forward && old.file !== rule.dataset.after) continue;
            const file = forward ? rule.dataset.after : rule.dataset.before;
            // With no name pairs, the configuration file itself was renamed.
            let name = old.name;
            if (names.length) {
                const pair = names.find(p => p.old === name || p.new === name);
                if (!pair) continue;
                name = pair.old === name ? pair.new : pair.old;
            }
            const replacement = identity(file, name, old.scope);
            if (!after.has(replacement)) continue;
            const entry = document.createElement('span');
            entry.append(definition(from, old), ' → ', definition(to, after.get(replacement)));
            const note = rule.querySelector('span');
            if (note) entry.append(' ', note.textContent);
            const source = rule.querySelector('a').cloneNode(false);
            source.textContent = 'Release notes';
            entry.append(' (', source, ')');
            changes.push(entry);
            before.delete(key);
            after.delete(replacement);
        }
    }
    return changes;
}

async function compare(from, to) {
    if (from === to) {
        results.textContent = 'Choose two different versions to compare.';
        return;
    }
    results.textContent = 'Loading configuration indexes…';
    const [before, after] = await Promise.all([load(from), load(to)]);
    for (const key of before.keys()) {
        if (after.delete(key)) before.delete(key);
    }
    const renamed = matchRenames(before, after, from, to);
    const summary = document.createElement('p');
    summary.append(link(from + '/config/', 'INN ' + from), ' → ', link(to + '/config/', 'INN ' + to));
    results.replaceChildren(summary);
    if (!before.size && !after.size && !renamed.length) {
        summary.append(' · No differences in documented directive names.');
    }
    section('Renamed or moved', renamed);
    section('Added', Array.from(after.values(), item => definition(to, item)));
    section('Removed', Array.from(before.values(), item => definition(from, item)));
}

const to = versions.includes(params.get('to')) ? params.get('to') : versions[0];
const series = v => v.split('.').slice(0, 2).join('.');
const previous = versions.slice(versions.indexOf(to) + 1)
    .find(v => v.includes('.') && series(v) !== series(to));
const fallback = to === 'current' ? 'stable' : previous || versions[0];
const from = versions.includes(params.get('from')) ? params.get('from') : fallback;
form.elements.from.value = from;
form.elements.to.value = to;
form.hidden = false;
compare(from, to).catch(() => {
    results.textContent = 'Unable to load the configuration indexes. Try again or browse the manuals.';
});
