#!/usr/bin/env bash
# Run inside the emulator job of .github/workflows/emulator-check.yml.
set -u
mkdir -p shots
adb install -r universal.apk | tee shots/install.txt
adb shell dumpsys package com.findo.game | grep -m2 -E "versionName|versionCode" | tee shots/version.txt
adb logcat -c
adb shell monkey -p com.findo.game -c android.intent.category.LAUNCHER 1
for t in 8 20 35; do
  sleep $((t - ${prev:-0})); prev=$t
  adb exec-out screencap -p > "shots/after-${t}s.png"
done
# Tap the middle of the screen, as a player would on the title, and look again.
size=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1)
w=${size%x*}; h=${size#*x}
adb shell input tap $((w / 2)) $((h * 3 / 4))
sleep 6
adb exec-out screencap -p > shots/after-tap.png
adb shell pidof com.findo.game > shots/pid.txt && echo "running" >> shots/pid.txt || echo "NOT RUNNING" > shots/pid.txt
adb logcat -d | grep -iE "flutter|findo|AndroidRuntime|FATAL|Ads|BillingClient" | tail -300 > shots/logcat.txt
exit 0
