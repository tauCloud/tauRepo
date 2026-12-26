import json
from pathlib import Path
import tempfile
import unittest

from sync import LOCK, git, plan, sync


class MirrorTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        self.source = self.root / "upstream"
        self.source.mkdir()
        git(self.source, "init", "-q")
        (self.source / "LICENSE").write_text("Upstream notice")
        self.recipe = Path("packages/p/pace/xmake.lua")
        self.upstream = self.source / self.recipe
        self.upstream.parent.mkdir(parents=True)
        self.upstream.write_text('package("pace")\n')
        config = {"repository": "owner/repo", "branch": "main", "packages": ["pace"]}
        (self.root / "mirror.json").write_text(json.dumps(config))
        self.commit()

    def commit(self):
        git(self.source, "add", "-A")
        git(self.source, "-c", "user.name=Test", "-c", "user.email=test@example.com",
            "-c", "commit.gpgsign=false", "commit", "-qm", "snapshot")

    def test_update_and_noop(self):
        self.assertEqual(sync(self.root, self.source, check=True), 1)
        self.assertFalse((self.root / self.recipe).exists())
        sync(self.root, self.source)
        self.assertEqual(plan(self.root, self.source), {})
        (self.source / "README.md").write_text("unrelated")
        self.commit()
        self.assertEqual(plan(self.root, self.source), {})
        local = self.root / "packages/t/tautun/xmake.lua"
        local.parent.mkdir(parents=True)
        local.write_text("local only")
        self.upstream.write_text('package("pace")\nadd_versions("1.3.4", "test")\n')
        self.commit()
        self.assertEqual(set(plan(self.root, self.source)), {str(self.recipe), LOCK})
        sync(self.root, self.source)
        self.assertEqual(local.read_text(), "local only")
        self.assertEqual((self.root / self.recipe).read_bytes(), self.upstream.read_bytes())
        self.assertEqual(sync(self.root, self.source, check=True), 0)

    def test_local_collision_and_drift(self):
        local = self.root / self.recipe
        local.parent.mkdir(parents=True)
        local.write_text("local")
        with self.assertRaises(ValueError):
            sync(self.root, self.source)
        local.unlink()
        sync(self.root, self.source)
        local.write_text("edited")
        with self.assertRaises(ValueError):
            sync(self.root, self.source)
        self.assertEqual(local.read_text(), "edited")

    def test_removed_or_multifile_recipe_requires_review(self):
        sync(self.root, self.source)
        (self.upstream.parent / "fix.patch").write_text("new dependency")
        self.commit()
        with self.assertRaises(ValueError):
            sync(self.root, self.source)
        self.upstream.unlink()
        self.commit()
        with self.assertRaises(ValueError):
            sync(self.root, self.source)
        self.assertTrue((self.root / self.recipe).is_file())
