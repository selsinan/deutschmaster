#!/bin/bash
# Non-destructive build check. Does not install, reset a simulator or change signing.
set -euo pipefail
cd "$(dirname "$0")/.."
swift test
python3 -m unittest discover -s Scripts -q
xcodebuild -project DeutschMaster.xcodeproj -scheme DeutschMaster \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
