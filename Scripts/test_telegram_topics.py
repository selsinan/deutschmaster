import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import telegram_topics


class TopicTests(unittest.TestCase):
    def test_only_aggregate(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "result.json"
            path.write_text(json.dumps({"messages": [
                {"type": "message", "text": ["DTB ", {"text": "Hören"}], "file": "../unknown.pdf"},
                {"type": "message", "text": "dtb hören"},
                {"type": "message", "text": "https://example.org/lesen", "photo": "test.jpg"},
                {"type": "service", "text": "Schreiben"}]}))
            self.assertEqual(telegram_topics.summarize(path), {
                "messages": 3, "uniqueTexts": 1, "mediaReferences": 2,
                "Hören": 1, "Beruf": 1, "repeatedText": 1})
            with patch.object(telegram_topics, "LIMIT", 5), self.assertRaises(ValueError):
                telegram_topics.summarize(path)
            path.write_text('{"chats":[]}')
            with self.assertRaises(ValueError):
                telegram_topics.summarize(path)
