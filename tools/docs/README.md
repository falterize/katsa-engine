# Documentation tools

| Script | What it does |
| --- | --- |
| `pages.py` | Shared helpers (repository root, reading a file, page titles). |
| `buildSite.py` | Writes `mkdocs.yml` (MkDocs Material) and the home page from `docs/manual/manual.json` (`--check` for CI). |
| `buildClasses.py` | Writes one page per node class and API module of the new manual (`docs/manual/classes/`) from `docs/inventory`, keeping the hand-written text above the `generated` markers; also the Russian pages that exist (`--check` for CI). |
| `translateReference.py` | Writes the Russian node and API reference (`docs/translations/ru/reference/`) from the English pages and the dictionary `docs/translations/ru/reference.json` (`--check` fails on a stale or untranslated page, `--missing` lists the English sentences still to translate). |
| `siteHooks.py` | MkDocs hook: links that leave `docs/` point at the file on GitHub. |
| `buildDiagrams.py`, `diagrams/` | The dark/light diagrams in `docs/images/diagrams` (used by the home page). |

## The website

Preview locally: `pip install -r tools/docs/requirements.txt`, then `mkdocs serve`.

Publishing is the workflow `.github/workflows/docs.yml` (GitHub Pages):

1. Repository Settings > Pages > Source: **GitHub Actions**.
2. Run the workflow from the Actions tab (`docs` > Run workflow), or push to `main`.
3. The site appears at `https://falterize.github.io/katsa-engine/` (a root page that opens `/eng/`, `/rus/` ... by the visitor's language). To publish from a branch other than `main`, add that branch under Settings > Environments > `github-pages` > Deployment branches.

After changing `docs/manual/manual.json` or adding a page run `buildSite.py` (and `buildClasses.py` for class pages); the workflow checks both.
