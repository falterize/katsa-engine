# Documentation tools

| Script | What it does |
| --- | --- |
| `buildBook.py` | Writes `docs/book/README.md` and the previous/next footer of every book page from `docs/book/book.json` (`--check` for CI). |
| `buildSite.py` | Writes `mkdocs.yml` (MkDocs Material) with the navigation of the book (`--check` for CI). |
| `buildClasses.py` | Writes one page per node class and API module of the new manual (`docs/manual/classes/`) from `docs/inventory`, keeping the hand-written text above the `generated` markers; also the Russian pages that exist (`--check` for CI). |
| `translateReference.py` | Writes the Russian node and API reference (`docs/translations/ru/reference/`) from the English pages and the dictionary `docs/translations/ru/reference.json` (`--check` fails on a stale or untranslated page, `--missing` lists the English sentences still to translate). |
| `siteHooks.py` | MkDocs hook: links that leave `docs/` point at the file on GitHub. |
| `buildDiagrams.py`, `embedDiagrams.py`, `diagrams/` | The dark/light diagrams in `docs/images/diagrams` and their `<picture>` blocks in the guides. |

## The website

Preview locally: `pip install -r tools/docs/requirements.txt`, then `mkdocs serve`.

Publishing is the workflow `.github/workflows/docs.yml` (GitHub Pages):

1. Repository Settings > Pages > Source: **GitHub Actions**.
2. Run the workflow from the Actions tab (`docs` > Run workflow), or push to `main`.
3. The site appears at `https://falterize.github.io/katsa-engine/` (a root page that opens `/eng/`, `/rus/` ... by the visitor's language). To publish from a branch other than `main`, add that branch under Settings > Environments > `github-pages` > Deployment branches.

After changing `docs/book/book.json` run `buildBook.py` and `buildSite.py`; the workflow checks both.
