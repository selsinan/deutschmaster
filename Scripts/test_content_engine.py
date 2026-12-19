import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import content_engine as engine


class ContentEngineTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.source = self.root / "source"
        self.source.mkdir()
        self.out = self.root / "result"
        self.csv = self.source / "cards.csv"
        self.csv.write_text('Wort;TR\n"der Keks";"bisküvi; kurabiye"\n', encoding="utf-8-sig")

    def test_duplicates_and_versions(self):
        copy = self.source / "copy.csv"
        copy.write_bytes(self.csv.read_bytes())
        db = engine.database(self.out)
        self.addCleanup(db.close)
        seen = set()
        self.assertEqual(engine.ingest(db, self.csv, None, "1", seen)[1], "ready")
        self.assertEqual(engine.ingest(db, copy, None, "1", seen)[1], "duplicate")
        self.assertEqual(engine.ingest(db, copy, None, "1", set())[1], "cached")
        self.assertEqual(db.execute("SELECT COUNT(*) FROM evidence").fetchone()[0], 2)
        raw, state = db.execute("SELECT raw,state FROM evidence WHERE row_no=2").fetchone()
        self.assertEqual(json.loads(raw), ["der Keks", "bisküvi; kurabiye"])
        self.assertEqual(state, "pending")
        self.assertEqual(engine.ingest(db, copy, None, "2", set())[1], "ready")
        self.assertEqual(db.execute("SELECT COUNT(*) FROM runs").fetchone()[0], 2)

    def test_bad_input_and_html(self):
        (self.source / "bad.pdf").write_text("wrong")
        (self.source / "link.csv").symlink_to(self.csv)
        (self.source / "unsafe.csv").write_text("<script>alert(1)</script>")
        data = engine.run(self.source, self.out, None, "1")
        self.assertEqual(data["failed"], 1)
        self.assertEqual(data["ready"], 2)
        self.assertNotIn("<script>", (self.out / "report.html").read_text())
        self.assertFalse(data["duplicate"])
        with self.assertRaises(ValueError):
            engine.run(self.source, self.source / "nested", None, "1")

    def test_partial_retry(self):
        db = engine.database(self.out)
        self.addCleanup(db.close)
        good = {"page": 1, "method": "pdfkit", "lines": [{"text": "der Keks"}]}
        bad = {"page": 2, "method": "error", "lines": [], "issue": "unreadable"}
        with patch.object(engine, "extract", return_value=[good, bad]):
            self.assertEqual(engine.ingest(db, self.csv, None, "1", set())[1], "partial")
        with patch.object(engine, "extract", return_value=[dict(good, page=2)]) as mock:
            self.assertEqual(engine.ingest(db, self.csv, None, "1", set())[1], "ready")
            self.assertEqual(mock.call_args.args[2], {1})
        self.assertEqual(db.execute("SELECT COUNT(*) FROM evidence").fetchone()[0], 2)

    def test_flags(self):
        for text in ["ine", "die Betreuun", "die Hälfte yarısı", "123", "auf-"]:
            self.assertTrue(engine.classify(text)[2])
        self.assertEqual(engine.classify("die Betreuung"), ("die Betreuung", "noun", []))
        self.assertIn("lowConfidence", engine.classify("die Hälfte", .5)[2])

    def test_inventory_and_replaced_source(self):
        import content_checkpoint
        copy = self.source / "copy.csv"
        copy.write_bytes(self.csv.read_bytes())
        engine.run(self.source, self.out, None, "1")
        checkpoint = content_checkpoint.export(self.source, self.out, "1")
        self.assertEqual(checkpoint["counts"], {"ready": 1, "duplicate": 1})
        self.assertEqual(checkpoint["files"][0]["pages"], [1])
        self.assertEqual(checkpoint["files"][1]["same_as"], "cards.csv")
        self.assertNotIn("Keks", (self.out / "checkpoint.json").read_text())
        saved = content_checkpoint.snapshot(self.out, checkpoint)
        copy.write_text("changed")
        updated = content_checkpoint.export(self.source, self.out, "1")
        self.assertEqual(updated["counts"], {"ready": 1, "pending": 1})
        self.assertEqual(json.loads(saved.read_text()), checkpoint)
        self.assertNotEqual(updated["files"][0]["sha256"], updated["files"][1]["sha256"])

    def test_table_candidates(self):
        db = engine.database(self.out)
        self.addCleanup(db.close)
        page = {"page": 1, "method": "table", "lines": [
            {"text":"die Hälfte\tyarısı", "columns":{"de":"die Hälfte","tr":"yarısı"}},
            {"text":"ine\tdie Betreuun", "columns":{"de":"ine","tr":"die Betreuun"}},
            {"text":"die Betreuung", "columns":{"de":"die Betreuung"}}]}
        with patch.object(engine, "extract", return_value=[page]):
            engine.ingest(db, self.csv, None, "1", set())
        self.assertEqual(db.execute("SELECT headword,meaning FROM word_candidates").fetchall(),
                         [("die Hälfte","yarısı")])
        self.assertEqual(db.execute("SELECT count(*) FROM evidence").fetchone()[0],3)

    def test_zip_export_and_resume(self):
        import content_zip
        import content_checkpoint
        import zipfile
        path = self.source / "bundle.zip"
        with zipfile.ZipFile(path, "w") as archive:
            archive.writestr("nested/a.csv", self.csv.read_bytes())
            archive.writestr("../escape.csv", "unsafe")
            archive.writestr("nested.zip", "ignored")
        info = content_zip.expand(self.source)
        self.assertEqual(info, content_zip.expand(self.source))
        self.assertEqual(info[path.name]["skipped"], 2)
        self.assertFalse((self.root / "escape.csv").exists())
        engine.run(self.source, self.out, None, "1")
        data = content_checkpoint.export(self.source, self.out, "1", info)
        self.assertEqual(data["counts"], {"ready": 1, "duplicate": 1, "expanded": 1})
        dest = self.source / info[path.name]["directory"] / "0001.csv"
        dest.write_text("changed")
        self.assertIn("error", content_zip.expand(self.source)[path.name])
        self.assertEqual(dest.read_text(), "changed")

    def test_broken_zip(self):
        import content_zip
        (self.source / "broken.zip").write_bytes(b"bad")
        self.assertIn("error", content_zip.expand(self.source)["broken.zip"])
