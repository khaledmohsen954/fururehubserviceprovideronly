#!/usr/bin/env bash
set -euo pipefail

device=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
for runtime, entries in reversed(list(devices.items())):
    for device in entries:
        if ".iOS-" in runtime and device["name"].startswith("iPhone"):
            print(device["udid"])
            sys.exit(0)
sys.exit("No iPhone simulator available")
')
xcrun simctl bootstatus "$device" -b
app=build/ios/iphonesimulator/Runner.app
bundle=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$app/Info.plist")
xcrun simctl install "$device" "$app"
launch=$(xcrun simctl launch "$device" "$bundle")
pid=${launch##* }
# Wait for the native splash to give way to Flutter before saving the capture.
sleep 8
kill -0 "$pid"
xcrun simctl io "$device" screenshot ios-welcome.png
