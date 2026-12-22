# SPDX-License-Identifier: Apache-2.0
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import update_toolchain  # noqa: E402

DIGEST = 'sha256:' + 'a' * 64


def release(tag, **flags):
    assets = [{'name': f'Godot_v{tag}_linux.x86_64.zip', 'digest': DIGEST},
              {'name': f'Godot_v{tag}_export_templates.tpz', 'digest': DIGEST}]
    return {'tag_name': tag, 'assets': assets, **flags}


class UpdateToolchainTests(unittest.TestCase):
    def test_newest_stable_compares_versions_not_publish_order(self):
        releases = [release('4.7.3-stable'), release('4.9-beta1', prerelease=True),
                    release('4.8-stable'), release('4.10-stable', draft=True)]
        self.assertEqual(update_toolchain.newest_stable(releases)['tag_name'], '4.8-stable')
        releases.append(release('4.8.1-stable'))
        self.assertEqual(update_toolchain.newest_stable(releases)['tag_name'], '4.8.1-stable')

    def test_missing_or_weak_digest_is_refused(self):
        item = release('4.8-stable')
        item['assets'][1]['digest'] = None
        with self.assertRaises(ValueError):
            update_toolchain.locked_files(item)

    def test_lock_keeps_its_schema_and_checks_the_reported_build(self):
        files = update_toolchain.locked_files(release('4.8.1-stable'))
        lock = json.loads(update_toolchain.render_lock('4.8.1-stable', '4.8.1.stable.official.abc', files))
        current = json.loads((ROOT / 'release/toolchain.json').read_text())
        self.assertEqual(list(lock), list(current))
        self.assertEqual(lock['template_directory'], '4.8.1.stable')
        with self.assertRaises(ValueError):
            update_toolchain.render_lock('4.8-stable', '4.8.1.stable.official.abc', files)

    def test_project_feature_uses_the_minor_version(self):
        text = (ROOT / 'project.godot').read_text()
        self.assertIn('PackedStringArray("5.0", ', update_toolchain.project_with_feature(text, '5.0.2-stable'))
        with self.assertRaises(ValueError):
            update_toolchain.project_with_feature('[application]\n', '5.0-stable')


if __name__ == '__main__':
    unittest.main()
