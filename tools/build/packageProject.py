"""Package the project (source, assets, dependencies, empty scene categories) into a .katsa archive.

    python tools/build/packageProject.py --output dist
    python tools/build/packageProject.py --output dist --host build/host/linux/katsa   (fused exe)
    python tools/build/packageProject.py --output dist --with-validation   (adds validation/ for `katsa x.katsa --test`)
    python tools/build/packageProject.py --project ../my-game --host katsa.exe --platform windows --output dist
        (a game project laid over the engine: its conf.lua names the program and gives the icon and version)

The archive is named after source/engine/core/version.lua. Run it with `katsa Katsa-<version>.katsa`.
See docs/manual/platforms/01-running-and-packaging.md for every target platform.
"""

from pathlib import Path
import argparse
import hashlib
import re
import stat
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import appInfo  # noqa: E402
import icons  # noqa: E402
import packageKatsa  # noqa: E402
import peResources  # noqa: E402
import platformPackage  # noqa: E402
import restoreEmptyDirs  # noqa: E402


def project_version(root: Path) -> str:
    text = (root / 'source' / 'engine' / 'core' / 'version.lua').read_text(encoding='utf-8')
    match = re.search(r"value\s*=\s*'([^']+)'", text)
    if not match:
        raise ValueError('Cannot read the version from source/engine/core/version.lua')
    return match.group(1)


def package(
    root: Path,
    target: Path,
    host: Path | None = None,
    with_validation: bool = False,
    host_bytes: bytes | None = None,
    project: Path | None = None,
) -> Path:
    if not (root / 'main.lua').is_file():
        raise ValueError(f'Project is missing main.lua: {root}')
    target.parent.mkdir(parents=True, exist_ok=True)
    if host is None:
        files, directories = packageKatsa.write_zip(
            str(target), str(root), with_validation=with_validation, project=str(project) if project else None
        )
    else:
        temporary = target.with_suffix('.zip.tmp')
        try:
            files, directories = packageKatsa.write_zip(
                str(temporary),
                str(root),
                runtime=True,
                with_validation=with_validation,
                project=str(project) if project else None,
            )
            target.write_bytes((host_bytes if host_bytes is not None else host.read_bytes()) + temporary.read_bytes())
        finally:
            temporary.unlink(missing_ok=True)
        target.chmod(target.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    print(f'packed {files} files, {directories} empty folders -> {target}')
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=Path('dist'))
    parser.add_argument('--host', type=Path, help='katsa host executable to fuse with')
    parser.add_argument('--platform', choices=['linux', 'macos', 'windows'], help='also write the platform files (desktop entry, .app bundle, .ico)')
    parser.add_argument('--name', help='file name of the program (default: app.assemblyName, then identity)')
    parser.add_argument('--icon', type=Path, help='icon PNG (default: app.icon of conf.lua, then the engine icon)')
    parser.add_argument('--luajit', help='luajit used to read conf.lua')
    parser.add_argument('--with-validation', action='store_true', help='include validation/ (tests, fixtures) in the archive')
    parser.add_argument(
        '--project',
        type=Path,
        help='game project laid over the engine (its conf.lua gives the name, icon and version)',
    )
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    project = args.project.resolve() if args.project else None
    if project is not None and not (project / 'conf.lua').is_file() and not (project / 'main.lua').is_file():
        sys.exit(f'--project {project}: not a Katsa project (no conf.lua or main.lua)')
    # A fresh Git checkout has no empty scene categories; the archive must keep them.
    restoreEmptyDirs.restore(root)
    owner = project or root  # the folder whose conf.lua names the program
    info = appInfo.read(owner, args.luajit)
    name = args.name or (appInfo.file_name(info) if args.host else f'Katsa-{project_version(root)}')
    if args.host and args.platform == 'windows':
        name += '.exe'
    target = args.output / (name if args.host else name + '.katsa')
    icon = icons.choose(owner, info, args.icon)
    host_bytes = None
    if args.host and args.platform == 'windows':
        # The icon and version resources go into the host first; the archive is appended after.
        host_bytes = peResources.patch(args.host.read_bytes(), info, icon, target.stem)
    result = package(root, target, args.host, args.with_validation, host_bytes, project)
    if args.host and args.platform:
        written = getattr(platformPackage, args.platform)(result, info, icon, args.output)
        print(f'platform files -> {written}')
    print(hashlib.sha256(result.read_bytes()).hexdigest())


if __name__ == '__main__':
    main()
