"""Offline payload identity and tampering regressions. No Steam calls."""
import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('payload_verifier', Path(__file__).with_name('VerifyContent.py'))
verifier = importlib.util.module_from_spec(spec)
spec.loader.exec_module(verifier)


class PayloadIdentityTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.content = self.root/'Content'
        names = ['MawangCastle.exe','MawangCastle.pck','steam_api64.dll',
                 'libgodotsteam.windows.template_release.x86_64.dll','THIRD_PARTY_NOTICES.txt',
                 'licenses/Godot-COPYRIGHT.txt','licenses/GodotSteam_LICENSE.txt',
                 'licenses/NotoSansCJK_LICENSE.txt','licenses/NEXON_Maplestory_LICENSE.txt']
        artifacts = []
        for name in names:
            file = self.content/name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(b'offline fixture')
            artifacts.append(dict(path=name,bytes=file.stat().st_size,sha256=hashlib.sha256(file.read_bytes()).hexdigest()))
        self.manifest = dict(version='1.3.1',source_commit='a'*40,artifacts=artifacts,
                             vendor_dll_sha256={r['path']:r['sha256'] for r in artifacts if r['path'].endswith('.dll')})
        (self.root/'Scripts').mkdir()
        (self.root/'Scripts/package_identity.json').write_text(json.dumps(dict(version='1.3.1',source_commit='a'*40)))
        self.save_manifest()

    def save_manifest(self):
        (self.content/'steam-build-manifest.json').write_text(json.dumps(self.manifest))

    @patch.object(verifier, 'pe_version', return_value=('1.3.1.0','1.3.1.0'))
    def test_v131_payload(self, _pe):
        self.assertEqual(verifier.verify(self.root)['version'], '1.3.1')

    @patch.object(verifier, 'pe_version', return_value=('1.3.2.0','1.3.2.0'))
    def test_v132_payload(self, _pe):
        self.manifest['version'] = '1.3.2'
        self.save_manifest()
        (self.root/'Scripts/package_identity.json').write_text(json.dumps(dict(version='1.3.2',source_commit='a'*40)))
        self.assertEqual(verifier.verify(self.root)['version'], '1.3.2')

    @patch.object(verifier, 'pe_version', return_value=('1.3.3.0','1.3.3.0'))
    def test_v133_payload(self, _pe):
        self.manifest['version'] = '1.3.3'
        self.save_manifest()
        (self.root/'Scripts/package_identity.json').write_text(json.dumps(dict(version='1.3.3',source_commit='a'*40)))
        self.assertEqual(verifier.verify(self.root)['version'], '1.3.3')

    def test_manifest_version_mismatch(self):
        self.manifest['version'] = '1.3.0'
        self.save_manifest()
        with self.assertRaisesRegex(ValueError, 'Wrong version'):
            verifier.verify(self.root)

    @patch.object(verifier, 'pe_version', return_value=('1.3.0.0','1.3.0.0'))
    def test_stale_pe_rejected(self, _pe):
        with self.assertRaisesRegex(ValueError, 'Wrong PE'):
            verifier.verify(self.root)

    def test_tampered_payload_rejected(self):
        (self.content/'MawangCastle.exe').write_bytes(b'changed payload')
        with self.assertRaisesRegex(ValueError, 'Hash mismatch'):
            verifier.verify(self.root)

    def test_extra_save_rejected(self):
        (self.content/'player.save').write_bytes(b'private fixture')
        with self.assertRaisesRegex(ValueError, 'Unexpected'):
            verifier.verify(self.root)


if __name__ == '__main__':
    unittest.main()
