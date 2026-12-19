"""Export a local inventory without any extracted text. Safe to run during ingestion."""
import argparse
import collections
import hashlib
import html
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

import content_engine as engine
import content_zip


def write_atomic(path, text):
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as f:
        f.write(text)
        f.flush()
        os.fsync(f.fileno())
    os.replace(f.name, path)


def inspect(source, output, version, archives=None):
    output.mkdir(mode=0o700, parents=True, exist_ok=True)
    records, unique = [], {}
    for directory, dirs, names in os.walk(source):
        root = Path(directory)
        dirs[:] = sorted(d for d in dirs if not d.startswith(".") and not (root / d).is_symlink())
        for name in sorted(names):
            path = root / name
            if name.startswith(".") or path.is_symlink() or not path.is_file():
                continue
            row = dict(file=str(path.relative_to(source)), state="pending", pages=[], issues=[],
                       rows=0, flagged=0, rights="unknown")
            records.append(row)
            if archives and row["file"] in archives:
                info = archives[row["file"]]
                if "error" in info:
                    row.update(state="failed", error=info["error"])
                else:
                    row.update(state="expanded", sha256=info["sha256"], directory=info["directory"],
                               members=len(info["members"]), skipped=info["skipped"])
                continue
            if path.suffix.lower() not in engine.TYPES:
                row["state"] = "ignored"
                continue
            try:
                digest = engine.fingerprint(path)
            except (OSError, ValueError):
                row["state"] = "invalid"
                continue
            row["sha256"] = digest
            kind = path.suffix.lower().replace(".jpeg", ".jpg")
            key = hashlib.sha256(f"{digest}:{version}:{kind}".encode()).hexdigest()
            row["run"] = key
            if key in unique:
                row["state"] = "duplicate"
                row["same_as"] = unique[key]["file"]
            else:
                unique[key] = row
    if (output / "content.sqlite").exists():
        db = sqlite3.connect((output / "content.sqlite").as_uri() + "?mode=ro", uri=True)
        try:
            db.execute("BEGIN")
            for key, row in unique.items():
                status = db.execute("SELECT state,error,rights FROM runs WHERE id=?", (key,)).fetchone()
                if not status:
                    continue
                row["state"], row["error"], row["rights"] = status
                for page, issue in db.execute(
                    "SELECT page,issue FROM pages WHERE run=? ORDER BY page", (key,)
                ):
                    if issue:
                        row["issues"].append({"page": page, "reason": issue})
                    else:
                        row["pages"].append(page)
                row["rows"], row["flagged"] = db.execute(
                    "SELECT count(*), count(nullif(flags,'')) FROM evidence WHERE run=?", (key,)
                ).fetchone()
        finally:
            db.close()
    for row in records:
        if row["state"] == "duplicate":
            base = unique[row["run"]]
            row["original_state"] = base["state"]
    return dict(timestamp=datetime.now(timezone.utc).isoformat(), version=version,
                counts=dict(collections.Counter(r["state"] for r in records)), files=records)


def export(source, output, version, archives=None):
    data = inspect(source, output, version, archives)
    write_atomic(output / "checkpoint.json", json.dumps(data, ensure_ascii=False, indent=2))
    names = {"expanded": "ZIP açıldı", "pending": "Bekliyor", "ready": "Tamamlandı", "failed": "Hata",
             "partial": "Kısmi", "duplicate": "Kopya", "invalid": "Geçersiz",
             "running": "Başladı", "ignored": "Desteklenmiyor", "new": "Sırada"}
    content = """<!doctype html><html lang="tr"><meta charset="utf-8">
    <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'">
    <title>MitKarte · Aktarım takibi</title><style>
    body{font:16px system-ui;color:#172447;background:#f4f6fb;margin:4%}
    h1{color:#4538b4}table{border-collapse:collapse;width:100%;background:white}
    td,th{padding:10px;text-align:left;border-bottom:1px solid #ddd;overflow-wrap:anywhere}
    th{background:#393277;color:white}tr.ready td:nth-child(2){color:#087b52}
    </style><h1>MitKarte · Aktarım takibi</h1>"""
    content += "<p>" + html.escape(data["timestamp"]) + " · " + " · ".join(
        f"{names.get(k,k)} {v}" for k, v in data["counts"].items()) + "</p>"
    content += """<p>Aktarım durumu yayın onayı değildir. Kaynak dosyaları değiştirilmedi.</p>
    <table><tr><th>Dosya<th>Durum<th>Başarılı sayfa<th>Satır<th>Uyarı<th>Not</tr>"""
    for row in data["files"]:
        reasons = {"person": "kişi algılandı", "unreadable": "okunamadı"}
        note = ", ".join(f'S. {x["page"]} · {reasons.get(x["reason"], x["reason"])}'
                         for x in row["issues"]) or row.get("error") or ""
        if "members" in row:
            note = f'{row["members"]} dosya · {row["skipped"]} atlandı · {row["directory"]}'
        if "same_as" in row:
            note = row["same_as"] + " · " + names[row["original_state"]]
        values = [row["file"], names[row["state"]], len(row["pages"]), row["rows"], row["flagged"], note]
        content += f'<tr class="{row["state"]}">' + "".join(
            "<td>" + html.escape(str(v)) + "</td>" for v in values) + "</tr>"
    write_atomic(output / "checkpoint.html", content + "</table></html>")
    return data


def snapshot(output, data):
    folder = output / "checkpoints"
    folder.mkdir(mode=0o700, exist_ok=True)
    path = folder / (data["timestamp"].replace(":", "-") + ".json")
    with path.open("x", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.flush()
        os.fsync(f.fileno())
    return path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--snapshot", action="store_true", help="Tarihli durum kaydı sakla")
    parser.add_argument("--ingest", action="store_true", help="Aktar ve tarihli durum kaydı sakla")
    parser.add_argument("--expand-zips", action="store_true", help="ZIP belgelerini ayrı dizinlere aç")
    args = parser.parse_args()
    source = args.folder.expanduser().resolve()
    if not source.is_dir():
        parser.error("Klasör bulunamadı.")
    os.umask(0o077)
    output = engine.DEFAULT / hashlib.sha256(str(source).encode()).hexdigest()[:16]
    if output == source or source in output.parents:
        parser.error("Sonuç dizini kaynak klasörünün içinde olamaz.")
    version = hashlib.sha256((engine.TOOLS / "Extract.swift").read_bytes()
                             + Path(engine.__file__).read_bytes()).hexdigest()
    archives = content_zip.expand(source) if args.expand_zips else {}
    failed = any("error" in info or info["skipped"] for info in archives.values())
    try:
        if args.ingest:
            return subprocess.call([sys.executable, engine.__file__, str(source)]) or int(failed)
        return int(failed)
    finally:
        data = export(source, output, version, archives)
        if args.snapshot or args.ingest:
            print(snapshot(output, data))
        print(data["counts"])
        print(output / "checkpoint.html")


if __name__ == "__main__":
    sys.exit(main())
