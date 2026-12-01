#!/usr/bin/env bash
set -euo pipefail

package=com.futurehub.service_provider
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -W -n "$package/.MainActivity"
# UI Automator reads Flutter's accessibility labels after the first frame.
for attempt in {1..12}; do
  adb shell uiautomator dump /sdcard/futurehub-window.xml >/dev/null 2>&1 || continue
  if adb exec-out cat /sdcard/futurehub-window.xml | python3 -c '
import json, sys, xml.etree.ElementTree as ET
from pathlib import Path
wanted = json.loads(Path("i18n/ar.json").read_text())["signIn"]
tree = ET.fromstring(sys.stdin.buffer.read())
sys.exit(0 if any(wanted in value for node in tree.iter() for value in node.attrib.values()) else 1)
'; then
    adb exec-out screencap -p > android-welcome.png
    exit 0
  fi
  sleep 2
done
echo "Welcome screen did not present the sign-in action" >&2
exit 1
