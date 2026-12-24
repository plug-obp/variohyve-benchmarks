"""Verify the correspondence between a public download and its native payload."""
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import tarfile
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location('check_preview', Path(__file__).resolve().parents[1] / 'scripts/check-preview.py')
preview = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(preview)


class PreviewAssetTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.assets = Path(temp.name)
        self.name = 'variohyve-lean-0.9.0-macos-arm64.tar.gz'
        self.link = f'<a href="https://github.com/plug-obp/variohyve-benchmarks/releases/download/v0.9.0/{self.name}">Lean</a>'
        source = {'commit': 'b' * 40, 'tag': 'v0.9.0'}
        self.asset = dict(name=self.name, kind='lean', platform='macos', architecture='arm64', target='arm64-apple-darwin',
                          ci_artifact=None, build_origin={'source_commit': source['commit']})
        self.manifest = dict(version='0.9.0', source=source, assets=[self.asset])
        self.identity = dict(format='vh-native-bundle-v1', version='0.9.0', revision=source['commit'],
                             releaseTag=source['tag'], trackedChanges=[], system='Darwin', architecture='arm64',
                             target='arm64-apple-darwin')

    def package(self, **overrides):
        path = self.assets / self.name
        files = {'bin/variohyve-lean-cli': b'cli', 'libexec/semanticsConformance': b'vm'}
        hashes = {name: hashlib.sha256(data).hexdigest() for name, data in files.items()}
        files['manifest.json'] = json.dumps({**self.identity, 'sha256': hashes, **overrides}).encode()
        with tarfile.open(path, 'w:gz') as archive:
            for name, data in files.items():
                member = tarfile.TarInfo('variohyve-native/' + name)
                member.size, member.mode = len(data), 0o755
                archive.addfile(member, io.BytesIO(data))
        self.asset.update(bytes=path.stat().st_size, sha256=hashlib.sha256(path.read_bytes()).hexdigest())

    def test_java_only_history(self):
        manifest = dict(version='0.1.0', assets=[{'name': 'starter.zip'}])
        preview.check_assets(manifest, '<a href="/v0.1.0/starter.zip">Download</a>', None)

    def test_download_and_tagged_payload(self):
        self.package()
        preview.check_assets(self.manifest, self.link, self.assets)
        self.asset['sha256'] = '0' * 64
        with self.assertRaisesRegex(AssertionError, 'Unexpected SHA-256'):
            preview.check_assets(self.manifest, self.link, self.assets)

    def test_mismatched_metadata_despite_valid_outer_checksum(self):
        for field, value in [('revision', 'a' * 40), ('releaseTag', 'v0.8.2'), ('version', '0.8.2'),
                             ('trackedChanges', ['README']), ('system', 'Linux'),
                             ('architecture', 'x86_64'), ('target', 'x86_64-linux'), ('sha256', {})]:
            with self.subTest(field=field), self.assertRaises(AssertionError):
                self.package(**{field: value})
                preview.check_assets(self.manifest, self.link, self.assets)

    def test_link_and_provenance_without_archive(self):
        with self.assertRaisesRegex(AssertionError, 'Missing Lean download link'):
            preview.check_assets(self.manifest, self.link.replace('github.com', 'example.org'), None)
        self.asset['build_origin'] = {'source_commit': 'c' * 40}
        with self.assertRaisesRegex(AssertionError, 'build origin'):
            preview.check_assets(self.manifest, self.link, None)
