"""Small helpers shared by the documentation tools: the repository root, reading a file and the
title of a page."""
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))


def read(path):
    with open(path, newline='', encoding='utf-8') as handle:
        return handle.read()


def title_of(path):
    """The first level-one heading of a Markdown file, else its file name."""
    for line in read(path).splitlines():
        if line.startswith('# '):
            return line[2:].strip()
    return os.path.splitext(os.path.basename(path))[0]
