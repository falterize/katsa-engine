# Website translations

The documentation website can be read in several languages. This folder is the one place in the
repository that holds non-English text (an exception to the English-only rule, for the website only).

- `languages.json` lists the languages. The first is the default and lives in the site root; every
  other one is a site of its own under `/<code>/`.
- `<code>/ui.json` maps an English text of the generated parts (menu tabs, chapter names, home page)
  to its translation. A text without an entry stays English.
- `<code>/<path>.md` is the translation of `docs/<path>.md`. A page without a translation is shown in
  English with a notice, so a language grows page by page. Keep the page's `# Heading` first: it is
  the name in the menu.
- `ru/reference/` is generated: `python tools/docs/translateReference.py` translates the node and API reference sentence by sentence through `ru/reference.json` (English sentence to Russian). After the English reference changes, add the new sentences to the dictionary (`--missing` lists them) and run the script again.
- `<code>/index.md` is generated; run `python tools/docs/buildSite.py` after editing `ui.json`.

Add a language: add it to `languages.json`, create `<code>/ui.json`, run `buildSite.py`. The site
picks the language of the reader's system on the first visit (English otherwise) and remembers a
choice made in the selector next to the colour toggle.

Build both sites: `python tools/docs/mergeLanguages.py`, then `mkdocs build` and
`mkdocs build -f mkdocs.<code>.yml`.
