"""The languages of the website: the list, the interface strings and the translated pages of each.

Everything lives in docs/translations (the one place where the repository holds non-English text):
languages.json lists the languages (the first is the default, the one in the site root), and each
other language has a folder <code>/ with ui.json (English text -> translation, for the parts the
generator writes) and translated pages under the same paths as in docs/. A page that has no
translation is shown in English with a notice, so a language can grow page by page.
"""
import json
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
FOLDER = os.path.join(ROOT, 'docs', 'translations')
SKIP = ('ui.json', 'reference.json')


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def load():
    return json.loads(read(os.path.join(FOLDER, 'languages.json')))


def strings(code):
    path = os.path.join(FOLDER, code, 'ui.json')
    return json.loads(read(path)) if os.path.exists(path) else {}


def translator(code):
    """tr(english) -> the text in `code`, or the English text when there is none."""
    table = strings(code)
    return lambda text: table.get(text, text)


def page(code, relative):
    """Path of the translation of docs/<relative>, or None."""
    path = os.path.join(FOLDER, code, relative)
    return path if os.path.exists(path) else None


def overlay(code):
    """Files of the translation, relative to its folder (what replaces the English docs)."""
    base = os.path.join(FOLDER, code)
    for folder, _, names in os.walk(base):
        for name in names:
            if name not in SKIP or folder != base:
                yield os.path.relpath(os.path.join(folder, name), base)
