# SPDX-License-Identifier: Apache-2.0
"""A missing key shows its raw name in the app, so catch it before launch."""
import collections
from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
CALL = re.compile(r'\b(?:tr|translate|button|label|check|section|caption|set_status|menu_link|menu_field)'
                  r'\(\s*"([A-Z][A-Z0-9_]+)"')


def msgids():
    return re.findall(r'^msgid "([A-Z0-9_]+)"', (ROOT / 'i18n/en.po').read_text(), re.M)


class TranslationTests(unittest.TestCase):
    def test_keys_are_unique(self):
        repeated = [key for key, count in collections.Counter(msgids()).items() if count > 1]
        self.assertEqual(repeated, [])

    def test_literal_keys_in_the_interface_are_translated(self):
        # That drawer is titled with the chosen song's name, not with its own key.
        known = set(msgids()) | {'SONG_DETAILS'}
        missing = {}
        for path in sorted((ROOT / 'src').rglob('*.gd')):
            for key in CALL.findall(path.read_text()):
                # A trailing underscore is the fixed half of a composed key.
                if not key.endswith('_') and key not in known:
                    missing[key] = str(path.relative_to(ROOT))
        self.assertEqual(missing, {})


if __name__ == '__main__':
    unittest.main()
