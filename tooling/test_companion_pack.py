#!/usr/bin/env python3
"""Tests for tooling/companion_pack.py covering Android APK and iOS IPA checks."""
import io
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
SCRIPT = REPO / 'tooling/companion_pack.py'
CHARACTER = (REPO / 'tooling/companion/whale-girl.character.json').read_bytes()
IN_APK = 'assets/flutter_assets/assets/companion/whale-girl.zip'
IN_IPA = 'Payload/Runner.app/Frameworks/App.framework/flutter_assets/assets/companion/whale-girl.zip'


def _pack_bytes(character_bytes: bytes) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w') as zf:
        zf.writestr('character/character.json', character_bytes)
        zf.writestr('runtime/index.js', b'console.log("ok");')
    return buf.getvalue()


def _write_archive(path: Path, entries: dict[str, bytes]) -> None:
    with zipfile.ZipFile(path, 'w') as zf:
        for name, data in entries.items():
            zf.writestr(name, data)


class CompanionPackCheckTest(unittest.TestCase):
    def _run_check(self, path: Path) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, '-I', str(SCRIPT), 'check', str(path)],
            capture_output=True,
            text=True,
        )

    def test_accepts_credited_apk_and_ipa(self) -> None:
        pack = _pack_bytes(CHARACTER)
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / 'app.apk'
            ipa = Path(tmp) / 'app.ipa'
            _write_archive(apk, {IN_APK: pack})
            _write_archive(ipa, {IN_IPA: pack})
            self.assertEqual(self._run_check(apk).returncode, 0)
            self.assertEqual(self._run_check(ipa).returncode, 0)

    def test_rejects_missing_or_uncredited_ipa(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            missing = Path(tmp) / 'missing.ipa'
            _write_archive(missing, {'Payload/Runner.app/Info.plist': b'{}'})
            res_missing = self._run_check(missing)
            self.assertNotEqual(res_missing.returncode, 0)
            self.assertIn(IN_IPA, res_missing.stderr)

            wrong = Path(tmp) / 'wrong.ipa'
            _write_archive(wrong, {IN_IPA: _pack_bytes(b'{"id":"other"}')})
            res_wrong = self._run_check(wrong)
            self.assertNotEqual(res_wrong.returncode, 0)
            self.assertIn('not the credited one', res_wrong.stderr)


if __name__ == '__main__':
    unittest.main()
