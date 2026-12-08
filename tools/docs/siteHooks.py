"""MkDocs hook: links that leave docs/ (to source files, vendor READMEs...) point at GitHub.

Guides link to repository files with plain relative paths, which GitHub resolves. On the website
only docs/ exists, so such a link would be dead; here it is rewritten to the file on GitHub.
"""
import os
import re
import posixpath

REPO_BLOB = 'https://github.com/falterize/katsa-engine/blob/main/'
LINK = re.compile(r'(\]\()((?:\.\./)+[^)\s#]+)((?:#[^)\s]*)?\))')


def on_page_markdown(markdown, page, config, files):
    folder = posixpath.dirname('docs/' + page.file.src_uri)

    def repair(match):
        target = posixpath.normpath(posixpath.join(folder, match.group(2)))
        if target.startswith('docs/') or target.startswith('..'):
            return match.group(0)
        return match.group(1) + REPO_BLOB + target + match.group(3)

    return LINK.sub(repair, markdown)
