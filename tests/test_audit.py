import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1] / 'scripts/audit-modrinth-candidates.ps1'


class AuditTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(dir=TOOL.parents[1])
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / 'instance'
        self.root.mkdir()

    def audit(self, *args):
        return subprocess.run([shutil.which('pwsh') or 'powershell', '-NoProfile', '-NonInteractive',
                               '-File', str(TOOL), '-InstancePath', str(self.root), *map(str, args)],
                              capture_output=True, text=True, timeout=15)

    def test_no_guessed_environment(self):
        self.assertNotEqual(self.audit().returncode, 0)
        self.assertFalse(list(self.root.iterdir()))

    def test_offline_and_no_implicit_writes(self):
        for name in ('mods/test.jar', 'resourcepacks/loose/pack.mcmeta', 'mods/old.jar.disabled'):
            path = self.root / name
            path.parent.mkdir(exist_ok=True, parents=True)
            path.write_bytes(b'sample')
        result = self.audit('-Offline')
        self.assertEqual(result.returncode, 0, result.stderr)
        rows = json.loads(result.stdout)
        self.assertEqual({row['file'] for row in rows}, {'test.jar', 'loose', 'old.jar.disabled'})
        self.assertFalse(list(self.root.glob('*.json')))

    def test_report_exclusive_and_outside(self):
        (self.root / 'mods').mkdir()
        bad = self.root / 'bad.json'
        self.assertNotEqual(self.audit('-Offline', '-OutputPath', bad).returncode, 0)
        self.assertFalse(bad.exists())
        out = self.root.parent / 'report.json'
        self.assertEqual(self.audit('-Offline', '-OutputPath', out).returncode, 0)
        self.assertEqual(json.loads(out.read_text(encoding='utf-8-sig')), [])
        self.assertNotEqual(self.audit('-Offline', '-OutputPath', out).returncode, 0)

    def test_mocked_releases_and_network_failure(self):
        (self.root / 'mods').mkdir()
        for name in ('a.jar', 'b.jar'):
            (self.root / 'mods' / name).write_bytes(name.encode())
        script = """
        function Invoke-RestMethod($Headers, $TimeoutSec, $Uri) {
            if ($Uri -match 'version_file') {
                $global:n++
                if ($global:n -eq 2) { throw 'offline' }
                return @{ id='old'; project_id='example'; date_published='2024-01-01' }
            }
            if ($Uri -match '/version[?]') {
                if ($Uri -notmatch 'fabric' -or $Uri -notmatch '1.20.1') { throw 'wrong environment' }
                return @(
                    @{ id='old'; date_published='2024-01-01'; files=@(@{filename='old.jar'}) },
                    @{ id='new'; date_published='2024-02-01'; version_type='beta'; files=@(@{filename='new.jar'}) }
                )
            }
            return @{title='example'}
        }
        & $env:TEST_TOOL -InstancePath $env:TEST_ROOT -MinecraftVersion 1.20.1 -Loader fabric
        """
        import os
        result = subprocess.run([shutil.which('pwsh') or 'powershell', '-NoProfile', '-NonInteractive',
                                 '-Command', script], env=dict(os.environ, TEST_TOOL=str(TOOL), TEST_ROOT=str(self.root)),
                                capture_output=True, text=True, timeout=15)
        self.assertEqual(result.returncode, 0, result.stderr)
        first, second = json.loads(result.stdout)
        self.assertEqual(first['status'], 'candidate')
        self.assertEqual(first['latest_file'], 'new.jar')
        self.assertEqual(first['latest_channel'], 'beta')
        self.assertEqual(second['status'], 'lookup_error')
