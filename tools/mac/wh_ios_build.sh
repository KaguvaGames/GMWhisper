#!/bin/bash
# Builds GMWhisper.xcframework and links the whole demo app with it, without signing:
#     bash tools/mac/wh_ios_build.sh [work folder] [iphoneos|iphonesimulator]
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_gmwhisper_ios}"
SDK="${2:-iphoneos}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

[ -n "${SKIP_LIB:-}" ] || { echo "== xcframework"; bash "$ROOT/tools/mac/wh_ios_lib.sh" || exit 1; }

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMWhisper_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMWhisper/source/out"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMWhisper.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMWhisper.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMWhisper"
[ -d "$XP/GMWhisper.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$WORK/proj/extensions/GMWhisper/iOSSourceFromMac/GMWhisper.zip" -d "$XP/Fw"
ls "$XP/Fw"

echo "== xcodebuild ($SDK, no signing)"
[ "$SDK" = iphoneos ] && DEST="generic/platform=iOS" || DEST="generic/platform=iOS Simulator"
(cd "$XP" && xcodebuild -project GMWhisper.xcodeproj -scheme GMWhisper -configuration Release -sdk "$SDK" \
    -destination "$DEST" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 build > "$OUT/xcodebuild.log" 2>&1)
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
APP="$WORK/dd/Build/Products/Release-$SDK/GMWhisper.app"
echo "build ok: $APP"
lipo -info "$APP/GMWhisper"
echo "whisper functions in the app: $(nm "$APP/GMWhisper" 2>/dev/null | grep -c '__EXT_NATIVE__whisper_')"
ls "$APP/Frameworks" 2>/dev/null; ls -la "$APP/GMWhisper"
du -sh "$APP"
