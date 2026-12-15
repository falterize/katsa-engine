# Documentation style guide

For every page of `docs/manual/`. The model is the Godot documentation: short pages, one idea each,
plain words, an example for everything.

## A manual page

1. `# Title`: a noun or a task ("Moving a character", not "Movement system").
2. One sentence under the title: what this page is for.
3. A short **You will learn** list (not on class pages).
4. Sections with `##`. A section is a task or an idea, in the order the reader needs it.
5. Each section has code or a picture before the explanation grows past a paragraph.
6. **Next** line at the end: where to go from here (a link, not a summary).

Voice: second person ("you create a node"), present tense, no "simply", "just", "easily". Say what
a thing does, then how to use it, then what to watch for. Name the node or function exactly as it is
written in code (`Body3D`, `world3D:loadModel`), in backticks.

## Code

- Lua, four spaces, single quotes, 100 columns, camelCase properties, PascalCase option strings.
- A complete snippet starts with `-- example` and is run by the docs test: it may use `world` (a
  `World3D`) and `ui` (a `World2D`), nothing else. A fragment that cannot run alone starts with
  `-- fragment`. Never leave a block that is neither.
- Show the result in a comment (`-- 1.5`) when it is a value.
- A tutorial step is a whole file the reader can paste, not a patch; a step that changes a file
  says which lines changed in the text.
- Never invent API. If it is not in `docs/inventory`, it is not on the page.

## Callouts

Use MkDocs admonitions: `!!! tip`, `!!! note`, `!!! warning` (a mistake that breaks the game),
`!!! info "Real hardware"` (only a device can confirm it). At most two per page.

## Pictures and diagrams

Screenshots come from the engine itself (`KATSA_SHOT`), 1280x720, in `docs/images/manual/<section>/`,
with alt text. Diagrams are the existing dark/light pairs (`tools/docs/buildDiagrams.py`).

## Class pages

`docs/manual/classes/<Class>.md`: title, `Inherits`, one paragraph of description, an example, then
the generated tables between `<!-- generated:begin -->` and `<!-- generated:end -->` (properties,
signals, methods, with the hint text). Write only outside the markers; `buildClasses.py` rewrites
what is inside.

## Russian

The Russian page has the same path under `docs/translations/ru/manual/`, the same headings in the
same order, the same links and the same code. In `-- example` blocks the comments are translated;
project files of a tutorial (`lua title="path"` blocks) are identical in both languages, and the
test compares them. Technical names are not translated.
