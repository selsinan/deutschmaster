"""Install local exercise materials into a booted iOS simulator. No PDF/audio enters the app build."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile, BadZipFile

LIMIT = 180_000_000


def unpack(source, folder):
    if source.suffix.lower() == ".pdf":
        if source.stat().st_size > LIMIT:
            raise ValueError("PDF çok büyük")
        shutil.copyfile(source, folder / "paper.pdf")
        return
    with ZipFile(source) as archive:
        files = [entry for entry in archive.infolist()
                 if not entry.is_dir() and "__MACOSX" not in entry.filename
                 and not Path(entry.filename).name.startswith(".")]
        pdfs = [x for x in files if x.filename.lower().endswith(".pdf")
                and "information" not in Path(x.filename).name.lower()]
        tracks = [x for x in files if x.filename.lower().endswith(".mp3")]
        if len(pdfs) != 1 or len(tracks) > 12:
            raise ValueError("Tek kitapçık ve en fazla 12 MP3 içeren paket gerekli")
        for index, entry in enumerate(pdfs + tracks):
            if not 0 < entry.file_size <= LIMIT:
                raise ValueError("Dosya boyutu geçersiz")
            dest = "paper.pdf" if not index else ("audio.mp3" if index == 1 else f"audio{index:02}.mp3")
            with archive.open(entry) as src, (folder / dest).open("wb") as out:
                shutil.copyfileobj(src, out)


def install(source, root):
    with tempfile.TemporaryDirectory(dir=root) as temp:
        staging = Path(temp)
        unpack(source, staging)
        pdf = (staging / "paper.pdf").read_bytes()
        if b"%PDF-" not in pdf[:1024]:
            raise ValueError("PDF okunamadı")
        digest = hashlib.sha256(pdf).hexdigest()
        sound = staging / "audio.mp3"
        expected = {
            "eb04a597536837e8df6713ebab62f58c82526980130eef7a14b0769179e1df0b":
                "259a69c6c70d5819ab45c9c78ab87d3507ab4b827df38cf4a5a3d33806cea912",
            "6a9a1220bf97af868a5fa00a1a4cecf27054fe59cd0a9ce30c85d6bef2ddd3cf":
                "10c185a876ea257625656897a07238cf60f220d6c048a82d8c58838fbdeafb6d",
        }
        if sound.exists() and digest in expected and hashlib.sha256(sound.read_bytes()).hexdigest() != expected[digest]:
            raise ValueError("MP3 kitapçığa ait değil")
        (staging / "title.txt").write_text(source.stem.replace("_", " "), encoding="utf-8")
        folder = root / digest
        folder.mkdir(exist_ok=True)
        for item in staging.iterdir():
            item.replace(folder / item.name)
        return digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources", nargs="+", type=Path)
    parser.add_argument("--bundle", default="com.example.deutschmaster")
    parser.add_argument("--device", default="booted")
    args = parser.parse_args()
    base = subprocess.check_output(
        ["xcrun", "simctl", "get_app_container", args.device, args.bundle, "data"], text=True
    ).strip()
    if not base or not Path(base).is_dir():
        sys.exit("Simülatörde önce uygulamayı çalıştırın.")
    root = Path(base) / "Documents" / "PracticePapers"
    root.mkdir(exist_ok=True, parents=True)
    failed = False
    for source in args.sources:
        try:
            if source.suffix.lower() not in (".pdf", ".zip"):
                raise ValueError("PDF veya ZIP seçin")
            install(source, root)
            print("Eklendi:", source.name)
        except (OSError, ValueError, BadZipFile, RuntimeError) as error:
            print("Eklenemedi:", source.name, error, file=sys.stderr)
            failed = True
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
