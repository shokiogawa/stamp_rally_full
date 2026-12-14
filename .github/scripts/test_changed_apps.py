import unittest

from changed_apps import APPS, changed_apps


class ChangedAppsTest(unittest.TestCase):
    def test_selects_only_changed_apps(self):
        paths = ["stamp_rally_v2_new/lib/main.dart", "stamp_rally_v2_company/test/a.dart"]
        self.assertEqual(changed_apps(paths), ["stamp_rally_v2_company", "stamp_rally_v2_new"])

    def test_ignores_unrelated_files_and_similar_names(self):
        self.assertEqual(changed_apps(["README.md", "stamp_rally_v2_new_extra/file"]), [])

    def test_ci_changes_validate_every_app(self):
        self.assertEqual(changed_apps([".github/workflows/flutter-ci.yml"]), list(APPS))
        self.assertEqual(changed_apps([".github/scripts/changed_apps.py"]), list(APPS))

    def test_accepts_deleted_application_root(self):
        self.assertEqual(changed_apps(["stamp_rally_v2_fvm"]), ["stamp_rally_v2_fvm"])


if __name__ == "__main__":
    unittest.main()
