"""MkDocs hook: <details> blocks, links that leave docs/ (to source files, vendor READMEs...) point at GitHub,
and a notice on pages that a language has not translated yet.

Guides link to repository files with plain relative paths, which GitHub resolves. On the website
only docs/ exists, so such a link would be dead; here it is rewritten to the file on GitHub.
"""
import os
import re
import posixpath

TRANSLATIONS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'docs', 'translations')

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
    return untranslated(LINK.sub(repair, markdown), page, config)


def untranslated(markdown, page, config):
    """In a non-default language, a page says above its text that it has no translation, or that the
    translation is early and the English text is the safe reference."""
    code, extra = config.extra.get('language'), config.extra
    if not code or code == 'en' or not extra.get('untranslated'):
        return markdown
    if os.path.exists(os.path.join(TRANSLATIONS, code, page.file.src_uri)):
        if page.file.src_uri == 'index.md':
            return markdown
        return '<p class="katsa-note">%s</p>\n\n%s' % (extra.get('translation_note'), markdown)
    return '!!! info ""\n    %s\n\n%s' % (extra['untranslated'], markdown)
