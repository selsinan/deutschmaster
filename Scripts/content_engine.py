"""MitKarte local editorial ingest. Python 3.10+, no cloud or third-party packages."""
import argparse
import collections
import csv
import hashlib
import html
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
import unicodedata

ROOT = Path(__file__).resolve().parent.parent
TOOLS = ROOT / "Scripts" / "ContentEngine"
DEFAULT = ROOT / ".content-engine"
TYPES = {".pdf": b"%PDF-", ".png": b"\x89PNG\r\n\x1a\n", ".jpg": b"\xff\xd8\xff",
         ".jpeg": b"\xff\xd8\xff", ".csv": b""}
DDL = """
CREATE TABLE IF NOT EXISTS runs(
 id TEXT PRIMARY KEY, digest TEXT, version TEXT, state TEXT, error TEXT,
 rights TEXT DEFAULT 'unknown', updated TEXT DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS sources(
 run TEXT REFERENCES runs(id), path TEXT, PRIMARY KEY(run,path));
CREATE TABLE IF NOT EXISTS pages(
 run TEXT REFERENCES runs(id), page INTEGER, method TEXT, issue TEXT,
 PRIMARY KEY(run,page));
CREATE TABLE IF NOT EXISTS evidence(
 run TEXT, page INTEGER, row_no INTEGER, raw TEXT, box TEXT, confidence REAL,
 normalized TEXT, kind TEXT, flags TEXT, state TEXT DEFAULT 'pending',
 PRIMARY KEY(run,page,row_no), FOREIGN KEY(run,page) REFERENCES pages(run,page));
CREATE TABLE IF NOT EXISTS word_candidates(
 run TEXT, page INTEGER, row_no INTEGER, headword TEXT, plural TEXT, language TEXT, meaning TEXT,
 PRIMARY KEY(run,page,row_no), FOREIGN KEY(run,page,row_no) REFERENCES evidence(run,page,row_no) ON DELETE CASCADE);
CREATE INDEX IF NOT EXISTS by_text ON evidence(normalized);
"""


def database(folder):
    folder.mkdir(mode=0o700, parents=True, exist_ok=True)
    conn = sqlite3.connect(folder / "content.sqlite")
    conn.execute("PRAGMA foreign_keys=ON")
    conn.executescript(DDL)
    return conn


def fingerprint(path):
    if not 0 < path.stat().st_size <= 256 * 1024**2:
        raise ValueError("sizeLimit")
    sha = hashlib.sha256()
    with path.open("rb") as src:
        head = src.read(1024)
        magic = TYPES[path.suffix.lower()]
        if not head.startswith(magic) or (not magic and b"\0" in head):
            raise ValueError("wrongFormat")
        sha.update(head)
        for block in iter(lambda: src.read(1024 * 1024), b""):
            sha.update(block)
    return sha.hexdigest()


def classify(text, confidence=None):
    value = " ".join(unicodedata.normalize("NFC", text).split())
    flags = []
    if confidence is not None and confidence < 0.85:
        flags.append("lowConfidence")
    if len(value) < 2 or not any(c.isalpha() for c in value):
        flags.append("nonWord")
    if value.lower() in {"ine", "betreuun", "die betreuun", "arbei", "arbeitsta"} or (
        value.endswith(("-", "…")) or value.count("(") != value.count(")") or "�" in value
    ):
        flags.append("fragment")
    if re.match(r"^(der|die|das|sich) ", value, re.I) and re.search("[şçğıİŞÇĞ]", value):
        flags.append("mixedColumns")
    if re.fullmatch(r"(?:der|die|das) [A-ZÄÖÜ][^\W\d_]*(?:-[^\W\d_]+)*", value):
        kind = "noun"
    elif value.endswith((".", "!", "?")):
        kind = "sentence"
    else:
        kind = "text"
    return value, kind, flags


def csv_pages(path):
    csv.field_size_limit(1_000_000)
    with path.open(encoding="utf-8-sig", newline="") as src:
        sample = src.read(8192)
        src.seek(0)
        try:
            dialect = csv.Sniffer().sniff(sample, delimiters=",;\t")
        except csv.Error:
            dialect = csv.excel
        rows = []
        for fields in csv.reader(src, dialect, strict=True):
            rows.append({"text": json.dumps(fields, ensure_ascii=False)})
            if len(rows) == 500:
                yield rows
                rows = []
        if rows:
            yield rows


def extract(path, tool, done):
    if path.suffix.lower() == ".csv":
        for page, lines in enumerate(csv_pages(path), 1):
            if page not in done:
                yield {"method": "csv", "page": page, "lines": lines}
        return
    with subprocess.Popen([str(tool), str(path), ",".join(map(str, sorted(done)))],
                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL) as proc:
        try:
            for line in proc.stdout:
                yield json.loads(line)
            if proc.wait():
                raise ValueError("extractFailed")
        finally:
            if proc.poll() is None:
                proc.kill()


def save_page(db, key, page):
    n = page["page"]
    method = page["method"]
    with db:
        db.execute("INSERT OR REPLACE INTO pages VALUES(?,?,?,?)", (key, n, method, page.get("issue")))
        for i, row in enumerate(page["lines"], 1):
            value, kind, flags = classify(row["text"], row.get("confidence"))
            columns = row.get("columns")
            if columns:
                head = columns.get("de", "")
                language = "en" if "en" in columns else "tr"
                meaning = columns.get(language, "")
                value, kind, flags = classify(head)
                if not head or not meaning or "ambiguous" in columns:
                    flags.append("checkColumns")
                if head.startswith(("Bsp.", "Lektion", "Wortschatz")) or re.match(
                    r"^(der|die|das|sich) ", meaning, re.I
                ):
                    flags.append("checkLayout")
                kind = "table"
                value = " | ".join(row["text"].split("\t"))
            if method == "csv":
                kind = "csv"
                value = " | ".join(json.loads(row["text"]))
                flags.append("mapColumns")
            db.execute("""INSERT INTO evidence
                (run,page,row_no,raw,box,confidence,normalized,kind,flags)
                VALUES(?,?,?,?,?,?,?,?,?)""",
                       (key, n, i, row["text"], json.dumps(row.get("box")), row.get("confidence"),
                        value, kind, ",".join(flags)))
            if columns and not flags:
                db.execute("INSERT INTO word_candidates VALUES(?,?,?,?,?,?,?)",
                           (key, n, i, head, columns.get("plural"), language, meaning))


def ingest(db, path, tool, version, seen):
    digest = fingerprint(path)
    kind = path.suffix.lower().replace(".jpeg", ".jpg")
    key = hashlib.sha256(f"{digest}:{version}:{kind}".encode()).hexdigest()
    with db:
        db.execute("INSERT OR IGNORE INTO runs(id,digest,version,state) VALUES(?,?,?,'new')",
                   (key, digest, version))
        db.execute("INSERT OR IGNORE INTO sources VALUES(?,?)", (key, str(path)))
    if key in seen:
        return key, "duplicate"
    seen.add(key)
    if db.execute("SELECT state FROM runs WHERE id=?", (key,)).fetchone()[0] == "ready":
        return key, "cached"
    done = {r[0] for r in db.execute(
        "SELECT page FROM pages WHERE run=? AND issue IS NULL", (key,))}
    with db:
        db.execute("UPDATE runs SET state='running',error=NULL WHERE id=?", (key,))
    try:
        for page in extract(path, tool, done):
            if page["page"] not in done:
                save_page(db, key, page)
        if fingerprint(path) != digest:
            with db:
                db.execute("DELETE FROM evidence WHERE run=?", (key,))
                db.execute("DELETE FROM pages WHERE run=?", (key,))
            raise ValueError("sourceChanged")
        pages, issues = db.execute(
            "SELECT count(*),count(issue) FROM pages WHERE run=?", (key,)).fetchone()
        if not pages:
            raise ValueError("noPages")
        state, error = ("partial", "pageIssues") if issues else ("ready", None)
    except (OSError, ValueError, csv.Error) as exc:
        state = "failed"
        error = str(exc) if str(exc) in {"sourceChanged", "noPages", "extractFailed"} else type(exc).__name__
    with db:
        db.execute("UPDATE runs SET state=?,error=?,updated=CURRENT_TIMESTAMP WHERE id=?",
                   (state, error, key))
    return key, state


def report(db, folder, files):
    esc = html.escape
    counts = collections.Counter()
    preview, errors, items = [], [], []
    labels = {"ready":"İşlendi", "cached":"Önceden işlendi", "duplicate":"Aynı dosya",
              "partial":"Kısmi", "failed":"Hata", "ignored":"Atlandı"}
    for path, key, status in files:
        counts[status] += 1
        items.append(f"<li>{esc(path)} — {esc(labels.get(status,status))}</li>")
        if not key or status == "duplicate":
            continue
        counts["wordCandidates"] += db.execute(
            "SELECT count(*) FROM word_candidates WHERE run=?", (key,)).fetchone()[0]
        for n, reason in db.execute("SELECT page,issue FROM pages WHERE run=? AND issue IS NOT NULL", (key,)):
            errors.append(f"<li>{esc(path)} · {n} — {esc(reason)}</li>")
        for method, n, i, value, kind, flags, confidence in db.execute("""
            SELECT method, page, row_no, normalized, kind, flags, confidence
            FROM pages JOIN evidence USING(run,page) WHERE run=? ORDER BY page,row_no""", (key,)):
            counts["lines"] += 1
            counts["flagged"] += bool(flags)
            counts[method] += 1
            if len(preview) < 500:
                score = "" if confidence is None else f" {confidence:.0%}"
                preview.append("<tr>" + "".join(f"<td>{esc(str(v))}</td>" for v in
                    [path, f"{n} / {i}", method+score, kind, value[:500], flags]) + "</tr>")
    body = """<!doctype html><html lang="tr"><meta charset="utf-8">
    <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
    <title>MitKarte · Kaynak inceleme</title><style>
    body{font:16px system-ui;color:#172447;background:#f4f6fb;margin:4%}
    h1{color:#4538b4}table{border-collapse:collapse;width:100%;background:white}
    td,th{padding:10px;text-align:left;border-bottom:1px solid #ddd;overflow-wrap:anywhere}
    th{background:#393277;color:white}td:last-child{color:#ad4600}li{line-height:1.6}
    </style><h1>MitKarte · Kaynak inceleme</h1>"""
    body += f"<h2>{len(files)} dosya · {counts['lines']} satır · {counts['wordCandidates']} kelime adayı · {counts['flagged']} uyarı</h2>"
    body += "<p>Tüm satırlar inceleme bekliyor. Hiçbir içerik yayımlanmadı.</p><ul>"
    body += "".join(items + errors) + "</ul><h2>İlk 500 satır</h2>"
    body += "<table><tr><th>Kaynak<th>Sayfa / sıra<th>Yöntem<th>Tür<th>Metin<th>Uyarı</tr>"
    body += "".join(preview) + "</table></html>"
    for name, data in [("report.html", body), ("summary.json", json.dumps(counts, indent=2))]:
        temp = folder / (name + ".tmp")
        temp.write_text(data, encoding="utf-8")
        temp.replace(folder / name)
    return counts


def run(source, folder, tool, version):
    if not source.is_dir() or source == folder or source in folder.parents:
        raise ValueError("Kaynak klasör mevcut olmalı ve sonuç dizinini içermemeli.")
    db = database(folder)
    seen, files = set(), []
    try:
        for directory, dirs, names in os.walk(source):
            root = Path(directory)
            dirs[:] = sorted(d for d in dirs if not d.startswith(".") and not (root / d).is_symlink())
            for name in sorted(names):
                path = root / name
                if name.startswith(".") or path.is_symlink() or not path.is_file():
                    continue
                relative = str(path.relative_to(source))
                key, state = None, "ignored"
                if path.suffix.lower() in TYPES:
                    print("İşleniyor", relative, flush=True)
                    try:
                        key, state = ingest(db, path, tool, version, seen)
                    except (ValueError, OSError):
                        state = "failed"
                files.append((relative, key, state))
        summary = report(db, folder, files)
        print(json.dumps(summary, ensure_ascii=False))
        print(folder / "report.html")
        return summary
    finally:
        db.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", nargs="?", type=Path)
    parser.add_argument("--demo", action="store_true", help="Özgün 30 satırlık test")
    args = parser.parse_args()
    if args.demo == bool(args.source):
        parser.error("Bir klasör ya da --demo seç.")
    os.umask(0o077)
    DEFAULT.mkdir(mode=0o700, exist_ok=True)
    swift = TOOLS / "Extract.swift"
    version = hashlib.sha256(swift.read_bytes() + Path(__file__).read_bytes()).hexdigest()
    tool = DEFAULT / ("extract-" + version[:16])
    if not tool.exists():
        with tempfile.TemporaryDirectory(dir=DEFAULT) as build:
            exe = Path(build) / "extract"
            subprocess.run(["swiftc", str(swift), "-o", str(exe)], check=True)
            exe.replace(tool)
    if args.demo:
        folder = Path(tempfile.mkdtemp(prefix="demo-", dir=DEFAULT))
        source = folder / "input"
        source.mkdir()
        subprocess.run(["swift", str(TOOLS / "Fixtures.swift"), str(source)], check=True)
        output = folder / "results"
        summary = run(source, output, tool, version)
        repeat = run(source, output, tool, version)
        with database(output) as db:
            actual = collections.Counter(row[0] for row in db.execute("SELECT normalized FROM evidence"))
        expected = collections.Counter(json.loads((folder / "expected.json").read_text()))
        print("Doğru satır", sum((expected & actual).values()), "/ 30")
        return int(actual != expected or repeat["cached"] != 3 or
                   summary["vision"] != 20 or summary["pdfkit"] != 10)
    source = args.source.expanduser().resolve()
    slug = hashlib.sha256(str(source).encode()).hexdigest()[:16]
    summary = run(source, DEFAULT / slug, tool, version)
    return int(bool(summary["failed"] or summary["partial"]))


if __name__ == "__main__":
    sys.exit(main())
