import json
from pathlib import Path
import plistlib
import subprocess
import tempfile
import unittest
from unittest.mock import patch, call
import import_telc as importer


def phone(name, state="Shutdown", kind="iPhone", available=True):
    return {"name": name, "udid": name, "deviceTypeIdentifier": "com.apple.CoreSimulator.SimDeviceType." + kind,
            "state": state, "isAvailable": available}


def listing(*phones):
    return json.dumps({"devices": {
        "com.apple.CoreSimulator.SimRuntime.iOS-16-4": [phone("old")],
        "com.apple.CoreSimulator.SimRuntime.iOS-27-3": list(phones),
    }})


class SimulatorTests(unittest.TestCase):
    @patch.object(importer, "simctl")
    def test_shutdown_booted_before_lookup(self, ctl):
        with tempfile.TemporaryDirectory() as temp:
            ctl.side_effect = [listing(phone("pad", kind="iPad"), phone("17")), "", temp]
            args = type("Args", (), dict(device="booted", bundle="bundle", run=False))
            root, udid, _ = importer.prepare(args)
            self.assertEqual(root, Path(temp) / "Documents/PracticePapers")
            self.assertTrue(root.is_dir())
            self.assertEqual(udid, "17")
            self.assertEqual(ctl.call_args_list[1:], [call("bootstatus", "17", "-b"),
                                                       call("get_app_container", "17", "bundle", "data")])

    @patch.object(importer, "simctl")
    def test_existing_phone_preferred(self, ctl):
        ctl.return_value = listing(phone("18"), phone("17", "Booted"))
        self.assertEqual(importer.select_phone("booted")["udid"], "17")

    @patch.object(importer, "simctl")
    def test_ambiguous_requires_device(self, ctl):
        ctl.return_value = listing(phone("17", "Booted"), phone("18", "Booted"))
        with self.assertRaisesRegex(SystemExit, "--device 17"):
            importer.select_phone("booted")
        self.assertEqual(importer.select_phone("18")["udid"], "18")

    @patch.object(importer, "simctl")
    def test_no_runtime(self, ctl):
        ctl.return_value = listing(phone("17", available=False))
        with self.assertRaisesRegex(SystemExit, "Components"):
            importer.select_phone("booted")

    @patch.object(importer, "simctl")
    def test_missing_app_is_actionable(self, ctl):
        ctl.side_effect = [listing(phone("17")), "", subprocess.CalledProcessError(148, ["xcrun"])]
        args = type("Args", (), dict(device="booted", bundle="bundle", run=False))
        with self.assertRaisesRegex(SystemExit, "⌘R"):
            importer.prepare(args)

    @patch.object(importer, "simctl")
    @patch.object(importer.subprocess, "run")
    def test_install_uses_built_bundle(self, run, ctl):
        def simulate_build(command, **kwargs):
            self.assertIn("platform=iOS Simulator,id=17", command)
            build = Path(command[command.index("-derivedDataPath") + 1])
            app = build / "Build/Products/Debug-iphonesimulator/DeutschMaster.app"
            app.mkdir(parents=True)
            (app / "Info.plist").write_bytes(plistlib.dumps({"CFBundleIdentifier": "test.id"}))
        run.side_effect = simulate_build
        self.assertEqual(importer.build_install("17"), "test.id")
        self.assertEqual(ctl.call_args.args[:2], ("install", "17"))


if __name__ == "__main__":
    unittest.main()
