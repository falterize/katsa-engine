"""Builds the Russian reference pages from the English ones and a dictionary.

    python tools/docs/translateReference.py            writes docs/translations/ru/reference/**
    python tools/docs/translateReference.py --check    fails when a page is stale or a text has no translation
    python tools/docs/translateReference.py --missing  prints the English texts that still need a translation (JSON)

The reference pages are generated from the engine (hints, source comments), so their sentences are
English. docs/translations/ru/reference.json maps each sentence to its translation; this script
substitutes them: descriptions of properties, methods, functions and signals, introductions and
headings. Code blocks, names, types, defaults and links stay as they are. A sentence with no entry
is reported, and --check (run by the reference test) fails until the dictionary has it, so the
Russian pages cannot fall behind the English ones.
"""
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
SOURCE = os.path.join(ROOT, 'docs', 'reference')
TARGET = os.path.join(ROOT, 'docs', 'translations', 'ru', 'reference')
DICTIONARY = os.path.join(ROOT, 'docs', 'translations', 'ru', 'reference.json')

HEADERS = {
    'Property': 'Свойство',
    'Type': 'Тип',
    'Default': 'По умолчанию',
    'Range / options': 'Диапазон / варианты',
    'Description': 'Описание',
    'Function': 'Функция',
    'Signal': 'Сигнал',
    'Arguments': 'Аргументы',
    'When': 'Когда',
    'Class': 'Класс',
    'Callback': 'Колбэк',
    'Meaning': 'Значение',
    'Module': 'Модуль',
    'Name': 'Имя',
    'Page': 'Страница',
}
PREFIXES = {
    'Node index: ': 'Указатель узлов: ',
    'Function index: ': 'Указатель функций: ',
    'Base class and inherited properties: ': 'Базовый класс и унаследованные свойства: ',
    'Types: ': 'Типы: ',
}
FIXED = {
    'Methods:': 'Методы:',
    'Functions:': 'Функции:',
    '## Functions': '## Функции',
    '## Properties': '## Свойства',
    '## Methods': '## Методы',
}
SHOWN = [
    (re.compile(r'^\*Shown when the node state allows it\.\*$'),
     lambda m: '*Показывается, когда это позволяет состояние узла.*'),
    (re.compile(r'^\*Shown when (`[^`]+`) = (`[^`]+`)\.\*$'),
     lambda m: '*Показывается при %s = %s.*' % (m.group(1), m.group(2))),
    (re.compile(r'^\*Shown when (`[^`]+`) is one of (.+)\.\*$'),
     lambda m: '*Показывается, когда %s — одно из %s.*' % (m.group(1), m.group(2))),
    (re.compile(r'^\*Shown when (`[^`]+`) is set\.\*$'),
     lambda m: '*Показывается, когда задано %s.*' % m.group(1)),
]
SUFFIX = re.compile(r'^(.*?)\s*(\*Shown when .*\*)$')


def load():
    with open(DICTIONARY, encoding='utf-8') as handle:
        return json.load(handle)


def shown(text):
    for pattern, build in SHOWN:
        match = pattern.match(text)
        if match:
            return build(match)
    return None


class Translator:
    def __init__(self, table):
        self.table = table
        self.missing = {}

    def text(self, english):
        english = english.strip()
        if not english or english in ('—', '-'):
            return english
        if english in self.table:
            return self.table[english]
        self.missing[english] = True
        return english

    def description(self, cell):
        """A description cell, with its optional `*Shown when ...*` suffix."""
        cell = cell.strip()
        match = SUFFIX.match(cell)
        suffix = ''
        if match and match.group(2):
            body, tail = match.group(1), match.group(2)
            suffix = shown(tail)
            if suffix is None:
                self.missing[tail] = True
                suffix = tail
            cell = body
        translated = self.text(cell) if cell else ''
        return (translated + ' ' + suffix).strip()


def cells(line):
    inner = line.strip()
    inner = inner[1:-1] if inner.endswith('|') else inner[1:]
    out, current, depth = [], '', 0
    index = 0
    while index < len(inner):
        char = inner[index]
        if char == '`':
            depth ^= 1
        if char == '\\' and index + 1 < len(inner):
            current += inner[index:index + 2]
            index += 2
            continue
        if char == '|' and depth == 0:
            out.append(current)
            current = ''
        else:
            current += char
        index += 1
    out.append(current)
    return [cell.strip() for cell in out]


def join(row):
    return '| ' + ' | '.join(row) + ' |'


def translatePage(lines, tr):
    out = []
    code = False
    skipNav = False
    column = None
    for raw in lines:
        line = raw.rstrip('\n')
        if line.startswith('<!-- book:nav -->'):
            skipNav = True
            continue
        if skipNav:
            if line.startswith('<!-- /book:nav -->'):
                skipNav = False
            continue
        if line.startswith('```'):
            code = not code
            out.append(line)
            continue
        if code or not line.strip():
            out.append(line)
            if not code:
                column = None
            continue
        if line.startswith('|'):
            row = cells(line)
            if all(re.match(r'^:?-+:?$', cell) for cell in row):
                out.append(line)
                continue
            if column is None:
                column = [cell for cell in row]
                out.append(join([HEADERS.get(cell, cell) for cell in row]))
                continue
            if len(row) == len(column):
                last = len(row) - 1
                row[last] = tr.description(row[last])
                out.append(join(row))
                continue
            out.append(join([tr.text(cell) for cell in row]))
            continue
        column = None
        if line.startswith('#'):
            marks, _, title = line.partition(' ')
            if marks in ('#', '##') or (marks == '###' and ' ' in title.strip()):
                out.append(marks + ' ' + tr.text(title))
            else:
                out.append(line)
            continue
        if line.startswith('- `'):
            head, dash, body = line.partition(' — ')
            if dash:
                out.append(head + dash + tr.description(body))
                continue
        done = False
        for prefix, replacement in PREFIXES.items():
            if line.startswith(prefix):
                out.append(replacement + line[len(prefix):])
                done = True
                break
        if done:
            continue
        if line in FIXED:
            out.append(FIXED[line])
        elif line.startswith('<!--') or line.startswith('---') or line.startswith('**Katsa'):
            out.append(line)
        else:
            out.append(tr.text(line))
    while out and not out[-1].strip():
        out.pop()
    return '\n'.join(out) + '\n'


def pages():
    for folder, _, names in os.walk(SOURCE):
        for name in sorted(names):
            if name.endswith('.md'):
                yield os.path.relpath(os.path.join(folder, name), SOURCE)


def build():
    tr = Translator(load())
    result = {}
    for relative in pages():
        with open(os.path.join(SOURCE, relative), encoding='utf-8') as handle:
            result[relative] = translatePage(handle.readlines(), tr)
    return result, tr


def main(argv):
    result, tr = build()
    if '--missing' in argv:
        print(json.dumps(list(tr.missing), ensure_ascii=False, indent=1))
        return 0
    stale = []
    for relative, text in result.items():
        path = os.path.join(TARGET, relative)
        current = None
        if os.path.exists(path):
            with open(path, encoding='utf-8') as handle:
                current = handle.read()
        if current != text:
            stale.append(relative)
            if '--check' not in argv:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, 'w', encoding='utf-8', newline='\n') as handle:
                    handle.write(text)
    if tr.missing:
        print('%d texts have no Russian translation (run with --missing)' % len(tr.missing))
    if '--check' in argv:
        if stale:
            print('stale Russian reference pages: ' + ', '.join(stale))
        return 1 if stale or tr.missing else 0
    print('wrote %d Russian reference pages (%d updated)' % (len(result), len(stale)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
