"""Checks `packageProject.py --project` with a synthetic Windows host (no toolchain needed).

    python tools/build/testPackageProject.py

Packs a tiny game project over the engine and checks that the program is named after the project's
conf.lua, its version is written into the .exe, and the project's files are in the archive.
"""

from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import testPeResources  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
CONF = """return {
    app = { assemblyName = 'TinyGame', version = '2.3.4' },
    window = { title = 'Tiny' },
}
"""


def main():
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        project = folder / 'tiny'
        project.mkdir()
        (project / 'conf.lua').write_text(CONF, encoding='utf-8')
        (project / 'tinyMarker.lua').write_text('return true\n', encoding='utf-8')
        host = folder / 'katsa.exe'
        host.write_bytes(testPeResources.synthetic())
        output = folder / 'out'
        result = subprocess.run(
            [sys.executable, str(ROOT / 'tools/build/packageProject.py'), '--project', str(project),
             '--host', str(host), '--platform', 'windows', '--output', str(output)],
            capture_output=True, text=True,
        )
        if result.returncode != 0:
            sys.exit(f'packageProject failed:\n{result.stdout}\n{result.stderr}')
        exe = output / 'TinyGame.exe'
        if not exe.is_file():
            sys.exit(f'expected {exe.name}, got {sorted(p.name for p in output.iterdir())}')
        data = exe.read_bytes()
        if '2.3.4'.encode('utf-16-le') not in data:
            sys.exit('the project version is not in the .exe version resource')
        with zipfile.ZipFile(exe) as archive:
            names = set(archive.namelist())
        if 'tinyMarker.lua' not in names or 'conf.lua' not in names:
            sys.exit('the project files are not in the archive')
        if (output / 'TinyGame.ico').is_file() is False:
            sys.exit('the Windows icon file was not written')
    print('packageProject --project: name, version and files come from the project')


if __name__ == '__main__':
    main()
