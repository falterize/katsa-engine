#!/usr/bin/env python3
"""Writes the generated part of every class page of the new manual: one page per node class
(docs/manual/classes/nodes/<Class>.md) and per API module (docs/manual/classes/api/<module>.md).

The facts come from docs/inventory (made from the runtime by `--test-docs.inventory`). A page has a
hand-written part (title, description, examples) and a generated part between the markers
`<!-- generated:begin -->` and `<!-- generated:end -->`. Only the generated part is rewritten; a
page that does not exist yet is created with a placeholder description to be written by hand.

    python tools/docs/buildClasses.py                 # create and update the pages
    python tools/docs/buildClasses.py --check         # fail when a generated part is stale
    python tools/docs/buildClasses.py Mesh3D Body3D   # only these classes
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import translateReference  # noqa: E402  (the dictionary of Russian hints)

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
INVENTORY = os.path.join(ROOT, 'docs', 'inventory')
OUT = os.path.join(ROOT, 'docs', 'manual', 'classes')
BEGIN, END = '<!-- generated:begin -->', '<!-- generated:end -->'
TODO = '<!-- description: write by hand -->'
KINDS = {'nodes': 'Node class', 'api': 'API module'}


def read(path):
    with open(path, newline='', encoding='utf-8') as handle:
        return handle.read()


def sections(text):
    """The inventory page without its title, as the lines that become the generated part."""
    lines = text.strip('\n').split('\n')
    if lines and lines[0].startswith('# '):
        lines = lines[1:]
    body = '\n'.join(lines).strip('\n')
    # Level-two headings of the inventory are level-two headings here too; the generated part has
    # no title of its own.
    return body


COLUMNS = {
    'key': 'ключ', 'type': 'тип', 'default': 'по умолчанию', 'min': 'мин', 'max': 'макс',
    'options': 'варианты', 'visible when': 'виден когда', 'hint': 'описание',
}
HEADINGS = [
    (re.compile(r'^## Properties \((\d+)\)$'), r'## Свойства (\1)'),
    (re.compile(r'^## Own methods$'), '## Собственные методы'),
    (re.compile(r'^Base chain: '), 'Цепочка базовых классов: '),
]


def russian(generated, translator):
    """The generated part in Russian: headings, column names and the hint of every row."""
    out = []
    for line in generated.split('\n'):
        for pattern, replacement in HEADINGS:
            line = pattern.sub(replacement, line)
        if line.startswith('| key |'):
            line = '| ' + ' | '.join(COLUMNS.get(c.strip(), c.strip()) for c in line.strip('| ').split(' | ')) + ' |'
        elif line.startswith('| ') and not line.startswith('| ---'):
            cut = line.rstrip(' |').rsplit(' | ', 1)
            if len(cut) == 2:
                line = cut[0] + ' | ' + translator.description(cut[1]) + ' |'
        out.append(line)
    return '\n'.join(out)


def new_page(kind, stem, generated):
    return '\n'.join([
        '# ' + stem, '', '*%s*' % KINDS[kind], '', TODO, '',
        BEGIN, generated, END, '',
    ])


def update(kind, stem, only, check, stale, translator=None):
    source = os.path.join(INVENTORY, kind, stem + '.md')
    target = os.path.join(OUT, kind, stem + '.md')
    generated = sections(read(source))
    if translator:
        target = target.replace(os.sep + 'docs' + os.sep + 'manual', os.sep + 'docs' + os.sep
                                + 'translations' + os.sep + 'ru' + os.sep + 'manual')
        generated = russian(generated, translator)
        if not os.path.exists(target):
            return
    if os.path.exists(target):
        text = read(target)
        found = re.search(re.escape(BEGIN) + r'.*?' + re.escape(END), text, re.S)
        if not found:
            raise SystemExit('%s has no generated markers' % target)
        new = text[:found.start()] + BEGIN + '\n' + generated + '\n' + END + text[found.end():]
    else:
        new = new_page(kind, stem, generated)
    if os.path.exists(target) and read(target) == new:
        return
    if check and not os.path.exists(target):
        return  # pages are added class by class while the manual is written
    stale.append(os.path.relpath(target, ROOT))
    if not check:
        os.makedirs(os.path.dirname(target), exist_ok=True)
        with open(target, 'w', newline='', encoding='utf-8') as handle:
            handle.write(new)


def main(argv):
    check = '--check' in argv
    only = [a for a in argv if not a.startswith('--')]
    stale = []
    table = translateReference.Translator(translateReference.load())
    for kind in KINDS:
        folder = os.path.join(INVENTORY, kind)
        for name in sorted(os.listdir(folder)):
            stem = name[:-3]
            if name.endswith('.md') and name != 'README.md' and (not only or stem in only):
                update(kind, stem, only, check, stale)
                update(kind, stem, only, check, stale, table)
    if table.missing and '--missing' in argv:
        print('\n'.join(sorted(table.missing)))
    if check and stale:
        print('class pages are stale: %s; run python tools/docs/buildClasses.py' % ', '.join(stale[:10]))
        return 1
    print('class pages: %d %s' % (len(stale), 'stale' if check else 'written'))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
