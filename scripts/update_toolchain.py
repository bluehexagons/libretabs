#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Move the checksum lock to the newest stable Godot release (decision 0032)."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import tempfile
import urllib.request

from install_toolchain import LOCK, ROOT, download, extract_editor

RELEASES = 'https://api.github.com/repos/godotengine/godot-builds/releases?per_page=100'
STABLE = re.compile(r'(\d+)\.(\d+)(?:\.(\d+))?-stable\Z')


def newest_stable(releases):
    """Compare version numbers: an older branch can publish a patch later."""
    stable = [(tuple(int(part or 0) for part in match.groups()), item)
              for item in releases
              if not item.get('draft') and not item.get('prerelease')
              and (match := STABLE.match(item['tag_name']))]
    if not stable:
        raise ValueError('No stable Godot release found')
    return max(stable, key=lambda entry: entry[0])[1]


def locked_files(release):
    tag = release['tag_name']
    digests = {asset['name']: asset.get('digest') or '' for asset in release['assets']}
    result = {}
    for kind, name in (('editor', f'Godot_v{tag}_linux.x86_64.zip'),
                       ('templates', f'Godot_v{tag}_export_templates.tpz')):
        algorithm, _, value = digests.get(name, '').partition(':')
        if algorithm != 'sha256' or not re.fullmatch(r'[0-9a-f]{64}', value):
            raise ValueError(f'{tag} has no published SHA-256 for {name}')
        result[kind] = {'file': name, 'sha256': value}
    return result


def render_lock(tag, version, files):
    template_directory = tag.replace('-', '.')
    if not version.startswith(template_directory + '.official.'):
        raise ValueError(f'Editor reports {version}, not an official {tag} build')
    return ('{\n'
            f'  "version": {json.dumps(version)},\n'
            f'  "release": {json.dumps(tag)},\n'
            f'  "template_directory": {json.dumps(template_directory)},\n'
            f'  "editor": {json.dumps(files["editor"])},\n'
            f'  "templates": {json.dumps(files["templates"])}\n'
            '}\n')


def project_with_feature(text, tag):
    feature = '.'.join(tag.split('-')[0].split('.')[:2])
    updated, count = re.subn(r'(config/features=PackedStringArray\()"\d+\.\d+"',
                             rf'\g<1>"{feature}"', text)
    if count != 1:
        raise ValueError('project.godot must list one engine feature version')
    return updated


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true',
                        help='Report whether a newer stable release exists; change nothing')
    args = parser.parse_args()
    request = urllib.request.Request(RELEASES, headers={'User-Agent': 'libretabs-toolchain'})
    with urllib.request.urlopen(request, timeout=60) as response:
        release = newest_stable(json.load(response))
    tag = release['tag_name']
    if tag == LOCK['release']:
        print(f'Already on the newest stable release, {tag}')
        return 0
    print(f'Newer stable release: {tag} (locked: {LOCK["release"]})')
    if args.check:
        return 1
    files = locked_files(release)
    lock = {'release': tag, **files}
    with tempfile.TemporaryDirectory(prefix='libretabs-godot-') as temporary:
        directory = Path(temporary)
        editor = extract_editor(download('editor', directory, lock), directory)
        version = subprocess.check_output([editor, '--version'], text=True).strip()
    project = ROOT / 'project.godot'
    updated_project = project_with_feature(project.read_text(), tag)
    (ROOT / 'release/toolchain.json').write_text(render_lock(tag, version, files))
    project.write_text(updated_project)
    print(f'Updated release/toolchain.json and project.godot to {version}.\n'
          'Next: compare the new web_release.zip godot.html with src/platform/web_shell.html,\n'
          'read the upgrade guide, then run python3 scripts/verify.py --full.')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
