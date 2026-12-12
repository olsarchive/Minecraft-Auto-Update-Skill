import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1] / 'scripts/settings_guard.py'


class SettingsTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / 'instance'
        self.root.mkdir()
        self.options = self.root / 'options.txt'
        self.options.write_text('key_ride:key.mouse.4\nkey_jump:key.keyboard.space\n'
                                'resourcePacks:["b","a"]\nincompatibleResourcePacks:["b"]\n'
                                'lang:zh_cn\ngamma:0.5\n', encoding='utf-8')
        (self.root / 'config').mkdir()
        self.shader = self.root / 'config/iris.properties'
        self.shader.write_text('shaderPack=A.zip\n')
        self.base = self.root.parent / 'baseline.json'

    def call(self, action, want=0, *extra):
        p = subprocess.run([sys.executable, '-B', '-X', 'utf8', str(TOOL), action, str(self.root),
                            str(self.base), *extra], text=True, capture_output=True, timeout=10)
        self.assertEqual(p.returncode, want, p.stderr + p.stdout)
        return json.loads(p.stdout) if p.stdout else {}

    def test_preserved_and_recheck_exit(self):
        self.call('snapshot')
        self.call('check')
        self.options.write_text('key_ride:key.keyboard.r\nresourcePacks:["a","b"]\n')
        self.shader.unlink()
        changed = self.call('check', 1)['changes']
        for key in ('key_ride', 'key_jump', 'resourcePacks', 'lang', 'incompatibleResourcePacks', 'gamma'):
            self.assertIn(key, changed)
        self.assertIn('config/iris.properties', changed)

    def test_new_collision_even_when_existing_binding_unchanged(self):
        self.call('snapshot')
        with self.options.open('a') as f:
            f.write('key_new:key.mouse.4\n')
        self.assertTrue(self.call('check', 1)['collisions'])

    def test_no_overwrite_or_instance_output(self):
        self.call('snapshot')
        original = self.base.read_bytes()
        self.call('snapshot', 2)
        self.assertEqual(original, self.base.read_bytes())
        self.base = self.root / 'bad.json'
        self.call('snapshot', 2)
        self.assertFalse(self.base.exists())

    def test_no_silent_gap(self):
        self.options.unlink()
        self.call('snapshot', 2)
        self.options.write_text('key_x:a\nkey_x:b\n')
        self.call('snapshot', 2)

    def test_config_and_shader_parameters(self):
        extra = self.root / 'shaderpacks/A.zip.txt'
        extra.parent.mkdir()
        extra.write_text('x=1')
        self.call('snapshot')
        extra.write_text('x=2')
        self.assertIn('shaderpacks/A.zip.txt', self.call('check', 1)['changes'])

    def test_different_instance(self):
        self.call('snapshot')
        self.root = self.root.parent / 'other'
        self.root.mkdir()
        (self.root / 'options.txt').write_bytes(self.options.read_bytes())
        self.call('check', 2)
