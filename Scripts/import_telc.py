"""Install local exercise materials into an iPhone simulator. No PDF/audio enters the app build."""
import argparse
import hashlib
import json
import plistlib
import re
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile, BadZipFile

LIMIT = 180_000_000


DTB_PDF = "f4c07dfbf70bff1ad0a97b2917027b1b32ef3997042a55b194ca3e674c8701cf"


def audio_entries(archive):
    def order(entry):
        return [int(s) if s.isdigit() else s for s in re.split(r"(\d+)", Path(entry.filename).name.lower())]
    return sorted((entry for entry in archive.infolist()
                   if entry.filename.lower().endswith(".mp3")
                   and "__MACOSX" not in entry.filename
                   and not Path(entry.filename).name.startswith(".")), key=order)


def extract(archive, entries, folder, start):
    for index, entry in enumerate(entries, start):
        if not 0 < entry.file_size <= LIMIT:
            raise ValueError("Dosya boyutu geçersiz")
        dest = "paper.pdf" if not index else ("audio.mp3" if index == 1 else f"audio{index:02}.mp3")
        with archive.open(entry) as src, (folder / dest).open("wb") as out:
            shutil.copyfileobj(src, out)


def unpack(source, folder):
    if source.suffix.lower() == ".pdf":
        if source.stat().st_size > LIMIT:
            raise ValueError("PDF çok büyük")
        shutil.copyfile(source, folder / "paper.pdf")
        return []
    with ZipFile(source) as archive:
        files = [entry for entry in archive.infolist()
                 if not entry.is_dir() and "__MACOSX" not in entry.filename
                 and not Path(entry.filename).name.startswith(".")]
        pdfs = [x for x in files if x.filename.lower().endswith(".pdf")
                and "information" not in Path(x.filename).name.lower()]
        tracks = audio_entries(archive)
        if len(pdfs) != 1 or len(tracks) > 12:
            raise ValueError("Tek kitapçık ve en fazla 12 MP3 içeren paket gerekli")
        extract(archive, pdfs + tracks, folder, 0)
        return tracks


def install(source, root, audio_from=None):
    with tempfile.TemporaryDirectory(dir=root) as temp:
        staging = Path(temp)
        tracks = unpack(source, staging)
        pdf = (staging / "paper.pdf").read_bytes()
        if b"%PDF-" not in pdf[:1024]:
            raise ValueError("PDF okunamadı")
        digest = hashlib.sha256(pdf).hexdigest()
        if audio_from is not None:
            if digest != DTB_PDF or source.suffix.lower() != ".pdf":
                raise ValueError("--audio-from, b2-modelltest-bsk.pdf ile kullanılmalı")
            with ZipFile(audio_from) as archive:
                tracks = audio_entries(archive)
                if not 1 <= len(tracks) <= 12:
                    raise ValueError("Ses paketinde 1–12 MP3 olmalı. PDF tek başına da eklenebilir.")
                extract(archive, tracks, staging, 1)
        sound = staging / "audio.mp3"
        if digest == DTB_PDF and sound.exists():
            print("DTB ses eşleşmesi doğrulanmadı. Kayıt sırasını kontrol edin:")
            for entry in tracks:
                print("  ", entry.filename)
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
        if sound.exists():
            for old in folder.glob("audio[0-9][0-9].mp3"):
                if not (staging / old.name).exists():
                    old.unlink()
        for item in staging.iterdir():
            item.replace(folder / item.name)
        return digest


def simctl(*args):
    return subprocess.run(["xcrun", "simctl", *args], check=True, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout.strip()


def select_phone(requested):
    devices = json.loads(simctl("list", "devices", "available", "--json"))["devices"]
    phones = []
    for runtime, entries in devices.items():
        match = re.search(r"\.iOS-(\d+(?:-\d+)*)$", runtime)
        if not match:
            continue
        version = tuple(map(int, match.group(1).split("-")))
        for entry in entries:
            kind = entry.get("deviceTypeIdentifier", entry["name"]).split(".")[-1]
            if version >= (17,) and kind.startswith("iPhone") and entry.get("isAvailable", True):
                phones.append((version, entry))
    if not phones:
        sys.exit("iOS 17+ iPhone simülatörü bulunamadı. Xcode → Settings → Components "
                 "altında iOS Simulator kurulumunu tamamlayın. Ardından Window → "
                 "Devices and Simulators → Simulators → + ile bir iPhone ekleyin.")
    if requested != "booted":
        for _, phone in phones:
            if phone["udid"].lower() == requested.lower():
                return phone
        sys.exit("Bu iPhone bulunamadı. xcrun simctl list devices available ile UDID’yi kontrol edin.")
    active = [p for _, p in phones if p["state"] in ("Booted", "Booting")]
    if len(active) > 1:
        choices = "\n".join(f"{p['name']}  --device {p['udid']}" for p in active)
        sys.exit("Birden fazla iPhone açık. Komuta bir cihaz ekleyin.\n" + choices)
    if active:
        return active[0]
    return max(phones, key=lambda pair: (pair[1].get("lastBootedAt") or "", pair[0]))[1]


def start_simulator(requested):
    phone = select_phone(requested)
    udid = phone["udid"]
    print(f"Simülatör hazırlanıyor · {phone['name']} ({udid})", flush=True)
    # Boot the runtime directly. Simulator.app is not installed at a fixed path.
    simctl("bootstatus", udid, "-b")
    return udid


def build_install(udid):
    project = Path(__file__).resolve().parents[1] / "DeutschMaster.xcodeproj"
    print("Deutsch Master simülatör için derleniyor…", flush=True)
    with tempfile.TemporaryDirectory(prefix="deutschmaster-build-") as build:
        subprocess.run(["xcrun", "xcodebuild", "-quiet", "-project", str(project),
                        "-scheme", "DeutschMaster", "-configuration", "Debug",
                        "-destination", f"platform=iOS Simulator,id={udid}",
                        "-derivedDataPath", build, "build"], check=True)
        app = Path(build) / "Build/Products/Debug-iphonesimulator/DeutschMaster.app"
        with (app / "Info.plist").open("rb") as info:
            bundle = plistlib.load(info)["CFBundleIdentifier"]
        simctl("install", udid, str(app))
        return bundle


def prepare(args):
    device = start_simulator(args.device)
    bundle = build_install(device) if args.run else args.bundle
    try:
        base = simctl("get_app_container", device, bundle, "data")
    except subprocess.CalledProcessError as error:
        sys.exit(f"{bundle} için uygulama klasörü açılamadı. "
                 "Xcode’da bu iPhone’u seçip ⌘R ile çalıştırın veya komuta --run ekleyin.\n"
                 + (error.stderr or "").strip())
    if not base or not Path(base).is_dir():
        sys.exit("Simülatörde uygulama klasörü bulunamadı.")
    root = Path(base) / "Documents" / "PracticePapers"
    root.mkdir(exist_ok=True, parents=True)
    return root, device, bundle


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources", nargs="+", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--bundle", default="com.example.deutschmaster")
    mode.add_argument("--run", action="store_true", help="Projeyi derle, simülatöre yükle ve aç")
    parser.add_argument("--device", default="booted")
    parser.add_argument("--audio-from", type=Path, help="DTB PDF’ine yerel ZIP’ten MP3 ekle")
    args = parser.parse_args()
    if args.audio_from and len(args.sources) != 1:
        parser.error("--audio-from yalnızca tek PDF ile çalışır")
    for path in args.sources + ([args.audio_from] if args.audio_from else []):
        if not path.is_file():
            sys.exit(f"Dosya bulunamadı: {path}")
    root, device, bundle = prepare(args)
    failed = False
    for source in args.sources:
        try:
            if source.suffix.lower() not in (".pdf", ".zip"):
                raise ValueError("PDF veya ZIP seçin")
            install(source, root, args.audio_from)
            print("Eklendi:", source.name)
        except (OSError, ValueError, BadZipFile, RuntimeError) as error:
            print("Eklenemedi:", source.name, error, file=sys.stderr)
            failed = True
    if args.run:
        simctl("launch", device, bundle)
    if not failed:
        print("Bugün → Deneme sınavları listesini açın veya aşağı çekerek yenileyin.")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        detail = (error.stderr or error.stdout or "").strip()
        sys.exit(f"{' '.join(error.cmd)} başarısız oldu ({error.returncode}).\n{detail}")
    except (OSError, ValueError, plistlib.InvalidFileException, KeyError) as error:
        sys.exit(f"Simülatör aktarımı tamamlanamadı: {error}")
