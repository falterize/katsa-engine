"""List the Lua modules under source/ that no recorded run loaded (candidates for dead code).

    KATSA_LOADED_MODULES=/tmp/loaded.txt tools/dev/runTests.sh --test-v109   # repeat for more runs
    python tools/dev/deadModules.py /tmp/loaded.txt [more dumps...]

A module can be loaded only by a rare path (a plugin, a platform, a dynamic name): read the
list as questions, not verdicts.
"""

from pathlib import Path
import os
import sys


def main():
    root = Path(__file__).resolve().parents[2]
    loaded = set()
    for dump in sys.argv[1:]:
        loaded.update(Path(dump).read_text(encoding='utf-8').split())
    never = []
    for base, dirs, files in os.walk(root / 'source'):
        for name in files:
            if name.endswith('.lua'):
                rel = (Path(base) / name).relative_to(root).as_posix()[:-4]
                parts = rel.split('/')
                if parts[-1] == 'init':
                    parts = parts[:-1]
                if '.'.join(parts) not in loaded:
                    never.append(rel + '.lua')
    for path in sorted(never):
        print(path)
    print(f'{len(never)} modules were never loaded in {len(sys.argv) - 1} run(s)')


if __name__ == '__main__':
    main()
