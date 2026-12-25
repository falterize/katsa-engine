"""Copy a template folder of tools/project/templates, filling in its `{{name}}` placeholders.

Shared by createProject.py and createScene.py. A placeholder the caller does not fill is an error,
so a template and its script cannot drift apart silently.
"""

from pathlib import Path
import re
import shutil

TEMPLATES = Path(__file__).resolve().parent / 'templates'
PLACEHOLDER = re.compile(r'\{\{(\w+)\}\}')
TEXT = {'.lua', '.md', '.txt', '.json', ''}


def copy(name: str, target: Path, values: dict[str, str] | None = None) -> Path:
    """Copy templates/<name> into `target` (merging into what is there) and fill the placeholders."""
    values = values or {}
    source = TEMPLATES / name
    for path in sorted(source.rglob('*')):
        if path.is_dir() or '__pycache__' in path.parts:
            continue
        destination = target / path.relative_to(source)
        destination.parent.mkdir(parents=True, exist_ok=True)
        if path.suffix not in TEXT:
            shutil.copy2(path, destination)
            continue
        text = path.read_text(encoding='utf-8')
        missing = sorted(set(PLACEHOLDER.findall(text)) - set(values))
        if missing:
            raise KeyError(f'{path}: no value for {", ".join(missing)}')
        text = PLACEHOLDER.sub(lambda match: values[match.group(1)], text)
        destination.write_text(text, encoding='utf-8', newline='\n')
    return target
