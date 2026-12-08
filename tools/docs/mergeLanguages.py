#!/usr/bin/env python3
"""Prepares the docs folder of every non-default language: the English docs with the translated
pages laid over them, in .site/<code>/docs (what mkdocs.<code>.yml reads). Run before `mkdocs build`.
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import languages  # noqa: E402

ROOT = languages.ROOT


def merge(code):
    target = os.path.join(ROOT, '.site', code, 'docs')
    shutil.rmtree(target, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, 'docs'), target, ignore=shutil.ignore_patterns('translations'))
    for relative in languages.overlay(code):
        destination = os.path.join(target, relative)
        os.makedirs(os.path.dirname(destination), exist_ok=True)
        shutil.copyfile(os.path.join(languages.FOLDER, code, relative), destination)
    return target


def main():
    for entry in languages.load()[1:]:
        print('merged ' + os.path.relpath(merge(entry['code']), ROOT))
    return 0


if __name__ == '__main__':
    sys.exit(main())
