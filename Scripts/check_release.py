"""Verify a local MitKarte archive and App Store export. No network or uploads."""
import argparse
import datetime
import plistlib
from pathlib import Path
import subprocess
import tempfile


def verify(condition, detail):
    if not condition:
        raise SystemExit(f"Release check failed: {detail}")


def run(*args):
    return subprocess.check_output(args, stderr=subprocess.PIPE)


def plist(path):
    return plistlib.loads(path.read_bytes())


def signed_bundle(bundle, distribution):
    run("codesign", "--verify", "--strict", "--deep", bundle)
    info = plist(bundle / "Info.plist")
    identifier = info["CFBundleIdentifier"]
    profile = plistlib.loads(run("security", "cms", "-D", "-i", bundle / "embedded.mobileprovision"))
    entitlements = plistlib.loads(run("codesign", "-d", "--entitlements", ":-", bundle))
    prefix = profile["ApplicationIdentifierPrefix"][0]
    verify(entitlements["application-identifier"] == prefix + "." + identifier, identifier)
    verify(profile["ExpirationDate"] > datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None),
           f"{identifier} profile expired")
    if distribution:
        verify(not profile.get("ProvisionedDevices") and not profile.get("ProvisionsAllDevices")
               and profile["Entitlements"].get("beta-reports-active")
               and not entitlements.get("get-task-allow"), f"{identifier} is not a store build")
    apple = "com.apple.developer.applesignin"
    if bundle.suffix == ".app":
        verify(entitlements.get(apple) == ["Default"]
               and "Default" in profile["Entitlements"].get(apple, []),
               f"{identifier} Sign in with Apple")
    else:
        verify(apple not in entitlements, f"{identifier} unexpected Sign in with Apple")
    groups = entitlements["keychain-access-groups"]
    verify(groups[0] == prefix + "." + identifier, f"{identifier} private Keychain group")
    privacy = plist(bundle / "PrivacyInfo.xcprivacy")
    verify(privacy["NSPrivacyTracking"] is False, f"{identifier} tracking")
    verify(any(api["NSPrivacyAccessedAPIType"] == "NSPrivacyAccessedAPICategoryUserDefaults"
               and "CA92.1" in api["NSPrivacyAccessedAPITypeReasons"]
               for api in privacy["NSPrivacyAccessedAPITypes"]), f"{identifier} defaults reason")
    for language in ("tr", "en", "de"):
        folder = bundle / (language + ".lproj")
        verify((folder / "Localizable.strings").is_file(), f"{identifier} {language}")
        if bundle.suffix == ".app":
            descriptions = plist(folder / "InfoPlist.strings")
            for key in ("NSCameraUsageDescription", "NSMicrophoneUsageDescription",
                        "NSSpeechRecognitionUsageDescription"):
                verify(descriptions.get(key), f"{language} {key}")
            strings = plist(folder / "Localizable.strings")
            for key in ("intro", "local", "account", "friends", "speech", "services", "deletion"):
                verify(strings.get("privacy." + key), f"{language} privacy {key}")
                if key != "intro":
                    verify(strings.get("privacy." + key + "Body"), f"{language} privacy {key} text")
    return info, groups


def check(app, distribution):
    info, groups = signed_bundle(app, distribution)
    widget, widget_groups = signed_bundle(app / "PlugIns/TagesKarte.appex", distribution)
    for key in ("CFBundleVersion", "CFBundleShortVersionString", "DailyAccessGroup"):
        verify(info[key] == widget[key], f"app/widget mismatch in {key}")
    verify(info["DailyAccessGroup"] in groups and info["DailyAccessGroup"] in widget_groups,
           "missing shared widget Keychain group")
    identifier = info["CFBundleIdentifier"]
    verify(not identifier.startswith("com.example.") and widget["CFBundleIdentifier"] ==
           identifier + ".TagesKarte", "bundle identifiers")
    verify(info["CloudHost"].endswith(".supabase.co") and info["PublicKey"].startswith("sb_publishable_"),
           "cloud configuration must use a publishable key")
    verify(info["ITSAppUsesNonExemptEncryption"] is False, "confirm encryption declaration")
    verify((app / "Whisper-Licenses.txt").is_file(), "missing speech notices")
    for file in app.rglob("*"):
        verify(file.suffix.lower() not in {".p8", ".p12", ".xcconfig", ".pdf", ".zip", ".mp3"},
               f"unexpected bundled resource {file.name}")
    print("PASS", "Store IPA" if distribution else "Archive", identifier,
          info["CFBundleShortVersionString"], "build", info["CFBundleVersion"])
    return tuple(info[k] for k in ("CFBundleIdentifier", "CFBundleShortVersionString",
                                   "CFBundleVersion", "CloudHost", "PublicKey", "DailyAccessGroup"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("ipa", type=Path)
    args = parser.parse_args()
    app = args.archive / "Products/Applications/DeutschMaster.app"
    identity = check(app, False)
    for binary in (app / "DeutschMaster", app / "PlugIns/TagesKarte.appex/TagesKarte",
                   app / "Frameworks/whisper.framework/whisper"):
        symbols = args.archive / "dSYMs" / (binary.parent.name + ".dSYM")
        if binary.name == "whisper" and not symbols.exists():
            symbols = args.archive / "dSYMs/whisper.dSYM"
        def uuids(path):
            return {l.split()[1] for l in run("xcrun", "dwarfdump", "--uuid", path).splitlines()
                    if l.startswith(b"UUID:")}
        expected = uuids(binary)
        verify(expected and expected <= uuids(symbols), f"{binary.name} debug symbols")
        print("PASS symbols", binary.name)
    with tempfile.TemporaryDirectory() as folder:
        run("ditto", "-x", "-k", args.ipa, folder)
        verify(check(Path(folder) / "Payload/DeutschMaster.app", True) == identity,
               "export does not match archive")


if __name__ == "__main__":
    main()
