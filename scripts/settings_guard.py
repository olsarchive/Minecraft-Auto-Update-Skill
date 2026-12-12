"""Local-only settings snapshot and comparison. Never edits a game file."""
import argparse
import hashlib
import json
from pathlib import Path
import stat
import sys


def checked(path):
    info = path.lstat()
    if stat.S_ISLNK(info.st_mode) or getattr(info, 'st_file_attributes', 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT:
        raise ValueError(f'Linked path requires review: {path}')
    return path


def settings_files(folder, shaders=False):
    for path in sorted(folder.iterdir()):
        checked(path)
        if path.is_dir():
            yield from settings_files(path, shaders)
        elif path.is_file() and (not shaders or path.suffix.lower() in {'.txt', '.properties', '.json'}):
            yield path


def snapshot(root):
    raw = checked(root / 'options.txt').read_bytes()
    fields = {}
    for line in raw.decode('utf-8-sig').splitlines():
        if not line.strip():
            continue
        key, sep, value = line.partition(':')
        if not sep or not key or key in fields:
            raise ValueError(f'Malformed or duplicate option: {key}')
        fields[key] = value
    if not fields:
        raise ValueError('Empty options.txt')
    files = {}
    for name in ('config', 'shaderpacks'):
        folder = root / name
        if folder.exists() or folder.is_symlink():
            for path in settings_files(checked(folder), name == 'shaderpacks'):
                with path.open('rb') as stream:
                    files[path.relative_to(root).as_posix()] = hashlib.file_digest(stream, 'sha256').hexdigest()
    for path in root.glob('options*.txt'):
        if path.name != 'options.txt':
            files[path.name] = hashlib.sha256(checked(path).read_bytes()).hexdigest()
    return dict(schema=1, root=str(root), options=fields, files=files,
                options_sha256=hashlib.sha256(raw).hexdigest())


def collisions(options):
    bindings = {}
    for key, value in options.items():
        if key.startswith('key_') and value and value.split(':')[0] != 'key.keyboard.unknown':
            bindings.setdefault(value, set()).add(key)
    return {value: sorted(keys) for value, keys in bindings.items() if len(keys) > 1}


def compare(before, after):
    if before['schema'] != 1 or before['root'] != after['root']:
        raise ValueError('Wrong baseline schema or instance')
    changes = {}
    for kind in ('options', 'files'):
        a, b = before[kind], after[kind]
        for key in sorted(a.keys() | b.keys()):
            if a.get(key) != b.get(key):
                changes[key] = {'before': a.get(key), 'after': b.get(key)}
    old = collisions(before['options'])
    new = {v: keys for v, keys in collisions(after['options']).items() if not set(keys) <= set(old.get(v, []))}
    return dict(changes=changes, collisions=new, options_bytes_changed=before['options_sha256'] != after['options_sha256'])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['snapshot', 'check'])
    parser.add_argument('instance', type=Path)
    parser.add_argument('baseline', type=Path)
    args = parser.parse_args()
    root = args.instance.resolve(strict=True)
    baseline = args.baseline.resolve()
    if baseline.is_relative_to(root) or args.baseline.is_symlink():
        raise ValueError('Use a new private baseline outside the instance')
    current = snapshot(root)
    if args.action == 'snapshot':
        with baseline.open('x', encoding='utf-8') as f:
            json.dump(current, f, indent=2)
        print(json.dumps({'baseline': str(baseline), 'files': len(current['files'])}))
        return 0
    result = compare(json.loads(baseline.read_text(encoding='utf-8')), current)
    print(json.dumps(result, indent=2))
    return int(bool(result['changes'] or result['collisions']))


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
        print(f'Unable to verify settings: {exc}', file=sys.stderr)
        sys.exit(2)
