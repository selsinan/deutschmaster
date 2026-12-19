"""Count topic signals in one Telegram Desktop chat export. Never follow links or open media."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re

LIMIT = 64 * 1024 * 1024
TOPICS = {
    "Lesen": r"lesen|leseverstehen|lesetext",
    "Hören": r"hören|hörenverstehen|hörverstehen|hoeren|hörtext",
    "Schreiben": r"schreiben|forumsbeitrag|forenbeitrag|beschwerde|gesprächsnotiz",
    "Sprachbausteine": r"sprachbausteine|lückentext",
    "Sprechen": r"sprechen|mündlich|präsentation|smalltalk",
    "Beruf": r"beruf|dtb|arbeitszeit|betrieb|schicht|weiterbildung",
}


def summarize(path):
    if path.suffix.lower() != ".json" or path.is_symlink() or not path.is_file():
        raise ValueError("Tek kanala ait JSON dosyası gerekli.")
    with path.open("rb") as stream:
        raw = stream.read(LIMIT + 1)
    if len(raw) > LIMIT:
        raise ValueError("Daha kısa bir tarih aralığı seçin (en fazla 64 MiB).")
    data = json.loads(raw.decode("utf-8-sig"))
    if not isinstance(data, dict) or not isinstance(data.get("messages"), list):
        raise ValueError("Tek kanala ait bir dışa aktarım bekleniyor.")
    counts, seen = Counter(), set()
    for entry in data["messages"]:
        if not isinstance(entry, dict) or entry.get("type") != "message":
            continue
        counts["messages"] += 1
        if any(k in entry for k in ("file", "photo", "media_type")):
            counts["mediaReferences"] += 1
        value = entry.get("text", "")
        if isinstance(value, list):
            value = "".join(x if isinstance(x, str) else x["text"]
                            for x in value if isinstance(x, str) or
                            (isinstance(x, dict) and isinstance(x.get("text"), str)))
        if not isinstance(value, str):
            continue
        text = " ".join(re.sub(r"https?://\S+", " ", value.lower()).split())
        if not text:
            continue
        if text in seen:
            counts["repeatedText"] += 1
            continue
        seen.add(text)
        for tag, pattern in TOPICS.items():
            if re.search(r"\b(?:" + pattern + r")\b", text):
                counts[tag] += 1
    counts["uniqueTexts"] = len(seen)
    return dict(counts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    try:
        print(json.dumps(summarize(parser.parse_args().export), ensure_ascii=False, indent=2))
    except (OSError, ValueError, RecursionError):
        parser.error("JSON okunamadı. Tek kanal ve en fazla 64 MiB olacak şekilde dışa aktarın.")
