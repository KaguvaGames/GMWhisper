#!/bin/bash
# On the Mac mini: installs an autotest APK on the shared emulator, waits for "done RESULT" and prints the test's log.
#     bash wh_android_run.sh <apk> [seconds]
# Like ~/tools/emu_run.sh and with the same lock (one user at a time), but it goes on when adb loses the emulator for a
# while: a busy Mac does that.
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk
A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"
P=com.kaguva.gmwhisper; O=~/emu/$P; L=~/emu/.lock
for i in $(seq 1 1400); do
    mkdir $L 2>/dev/null && { echo $$ > $L/pid; break; }
    P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 "$P0" 2>/dev/null && rm -rf $L
    sleep 5
done
[ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap 'rm -rf $L' EXIT
bash ~/tools/emu_start.sh </dev/null >/dev/null 2>&1
rm -rf $O; mkdir -p $O
for i in $(seq 1 200); do [ "$($A shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 3; done   # a busy Mac needs minutes
sleep 15
for i in 1 2 3 4 5; do
    $A uninstall $P >/dev/null 2>&1
    I=$($A install -r -g "$1" 2>&1 | tail -1); echo "install: $I"
    [ "$I" = Success ] && break; sleep 20
done
[ "$I" = Success ] || exit 7
$A logcat -G 8M; $A logcat -c
$A shell am start -n "$P/$P.RunnerActivity" >/dev/null 2>&1
END=$(( $(date +%s) + ${2:-900} )); R="time limit"; GONE=0
while [ $(date +%s) -lt $END ]; do
    if grep -q "self-test took" $O/log.txt 2>/dev/null; then sleep 0.5; else sleep 4; fi
    $A logcat -d > $O/new.txt 2>/dev/null && [ -s $O/new.txt ] && mv $O/new.txt $O/log.txt
    grep -q "GMWhisper done RESULT" $O/log.txt 2>/dev/null && { R="finished"; break; }
    S=$($A shell "echo alive; pidof $P" 2>/dev/null)   # nothing at all: adb lost the emulator, wait
    if echo "$S" | grep -q alive && [ "$(echo "$S" | wc -l)" -lt 2 ]; then
        GONE=$((GONE + 1)); [ $GONE -ge 4 ] && { R="the app is gone"; break; }
    else GONE=0; fi
    T=$(grep -o "GMWhisper screenshot [a-z0-9]*" $O/log.txt 2>/dev/null | tail -1 | sed 's/.* //')   # a picture after each page's own
    [ -n "$T" ] && [ ! -s $O/$T.png ] && $A exec-out screencap -p > $O/$T.png
done
echo "end: $R"
grep -E "FATAL|signal [0-9]+ \(SIG|UnsatisfiedLink|dlopen failed|Force finishing.*$P|Killing.*$P" $O/log.txt | head -8
grep "GMWhisper" $O/log.txt | sed 's/.*GMWhisper //'
$A shell am force-stop $P; $A uninstall $P >/dev/null 2>&1
