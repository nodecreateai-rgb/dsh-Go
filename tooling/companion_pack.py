#!/usr/bin/env python3
"""The licensed whale-girl companion pack in Android and iOS release builds.

The pack stays out of the repository (docs/design/companion.md), so a fresh
checkout builds without it unless the release machine puts it back.

  tooling/companion_pack.py place SRC      app/assets/companion/whale-girl.zip from SRC,
                                           with the repository's character.json (the credit)
  tooling/companion_pack.py check PACKAGE  exit 1 unless APK or IPA carries the credited pack
"""
import importlib.util
import io
import sys
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
ASSET = REPO / 'app/assets/companion/whale-girl.zip'
IN_APK = 'assets/flutter_assets/assets/companion/whale-girl.zip'
IN_IPA = 'Payload/Runner.app/Frameworks/App.framework/flutter_assets/assets/companion/whale-girl.zip'
CHARACTER = 'character/character.json'


def _credited(pack: Path) -> bytes:
    spec = importlib.util.spec_from_file_location('bundle_companion_pack', REPO / 'tooling/ohos/bundle-companion-pack.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.credited(pack)


def place(src: Path) -> None:
    pending = ASSET.with_suffix('.zip.tmp')
    try:
        pending.write_bytes(_credited(src))
        pending.replace(ASSET)
    finally:
        pending.unlink(missing_ok=True)
    print(f'companion pack: {ASSET.relative_to(REPO)} from {src}')


def check(package: Path) -> None:
    character = (REPO / 'tooling/companion/whale-girl.character.json').read_bytes()
    member = IN_IPA if package.suffix.lower() == '.ipa' else IN_APK
    with zipfile.ZipFile(package) as outer:
        if member not in outer.namelist():
            sys.exit(f'{package.name}: no companion pack ({member})')
        with zipfile.ZipFile(io.BytesIO(outer.read(member))) as pack:
            if pack.read(CHARACTER) != character:
                sys.exit(f'{package.name}: the companion pack has its own {CHARACTER}, not the credited one')


if __name__ == '__main__':
    if len(sys.argv) != 3 or sys.argv[1] not in ('place', 'check'):
        sys.exit(__doc__)
    (place if sys.argv[1] == 'place' else check)(Path(sys.argv[2]))
