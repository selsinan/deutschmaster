"""Expand supported documents from local ZIPs into separate, private directories."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import stat
import tempfile
import zipfile

import content_engine as engine


def unpack(path):
    if path.stat().st_size > 256 * 1024**2:
        raise ValueError("archiveSize")
    with path.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest() if hasattr(hashlib, "file_digest") else hashlib.sha256(stream.read()).hexdigest()
        stream.seek(0)
        target = path.parent / ("ZIP-Export-" + digest[:16])
        if target.is_symlink():
            raise ValueError("unsafeTarget")
        if target.exists():
            manifest = target / ".manifest.json"
            if manifest.is_symlink() or not manifest.is_file():
                raise ValueError("targetExists")
            saved = json.loads(manifest.read_text())
            if saved["sha256"] != digest:
                raise ValueError("changedArchive")
            for row in saved["members"]:
                file = target / row["output"]
                if file.parent != target or file.is_symlink() or engine.fingerprint(file) != row["sha256"]:
                    raise ValueError("changedExport")
            return saved
        with zipfile.ZipFile(stream) as archive, tempfile.TemporaryDirectory(
                dir=path.parent, prefix=".export-") as tmp:
            entries = archive.infolist()
            if len(entries) > 1000 or sum(i.file_size for i in entries) > 512 * 1024**2:
                raise ValueError("archiveLimit")
            result = dict(sha256=digest, directory=target.name, members=[], skipped=0)
            for n, item in enumerate(entries, 1):
                name = Path(item.filename)
                ext = name.suffix.lower()
                if item.is_dir():
                    continue
                if (ext not in engine.TYPES or name.is_absolute() or "\\" in item.filename
                        or any(p.startswith(".") or p == "__MACOSX" for p in name.parts)
                        or stat.S_ISLNK(item.external_attr >> 16) or item.flag_bits & 1
                        or item.file_size > 256 * 1024**2):
                    result["skipped"] += 1
                    continue
                dest = Path(tmp) / f"{n:04d}{ext}"
                with archive.open(item) as src, dest.open("xb") as out:
                    shutil.copyfileobj(src, out, length=65536)
                result["members"].append(dict(name=item.filename, output=dest.name,
                                              sha256=engine.fingerprint(dest)))
            (Path(tmp) / ".manifest.json").write_text(json.dumps(result, ensure_ascii=False))
            Path(tmp).rename(target)
            return result


def expand(source):
    archives = {}
    for directory, dirs, names in os.walk(source):
        dirs[:] = [d for d in dirs if not d.startswith(".")]
        for name in sorted(names):
            path = Path(directory) / name
            if name.startswith(".") or path.suffix.lower() != ".zip" or path.is_symlink() or not path.is_file():
                continue
            try:
                archives[str(path.relative_to(source))] = unpack(path)
            except (OSError, ValueError, KeyError, TypeError, RuntimeError, zipfile.BadZipFile) as exc:
                archives[str(path.relative_to(source))] = {"error": type(exc).__name__}
    return archives
