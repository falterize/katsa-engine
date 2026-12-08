"""MkDocs hook: <details> blocks and links that leave docs/ (to source files, vendor READMEs...) point at GitHub.

Guides link to repository files with plain relative paths, which GitHub resolves. On the website
only docs/ exists, so such a link would be dead; here it is rewritten to the file on GitHub.
"""
import os
import re
import posixpath

REPO_BLOB = 'https://github.com/falterize/katsa-engine/blob/main/'
DETAILS = re.compile(r'<details>(<summary>.*?</summary>)(?:<br>)?')
LINK = re.compile(r'(\]\()((?:\.\./)+[^)\s#]+)((?:#[^)\s]*)?\))')


def summary(match):
    # The summary line is raw HTML, so its `code` spans are converted here.
    text = re.sub(r'`([^`]+)`', r'<code>\1</code>', match.group(1))
    return '<details markdown="1">' + text


def on_page_markdown(markdown, page, config, files):
    folder = posixpath.dirname('docs/' + page.file.src_uri)

    def repair(match):
        target = posixpath.normpath(posixpath.join(folder, match.group(2)))
        if target.startswith('docs/') or target.startswith('..'):
            return match.group(0)
        return match.group(1) + REPO_BLOB + target + match.group(3)

    # GitHub renders markdown inside <details>; here md_in_html needs the attribute, and the <br>
    # that spaces the summary on GitHub would double the theme's own padding.
    markdown = DETAILS.sub(summary, markdown)
    return LINK.sub(repair, markdown)
