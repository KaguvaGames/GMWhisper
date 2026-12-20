#!/bin/bash
# Builds libGMWhisper.dylib for both kinds of Mac:  bash tools/mac/wh_dylib.sh [build folder]
# Two builds and lipo, not one: ggml picks its files and instructions for one processor. Metal is only in the Apple chip's half
set -u
export PATH="$HOME/tools/bin:$PATH"
EXT="$(cd "$(dirname "$0")/../../source/GMWhisper_gml/extensions/GMWhisper" && pwd)"
B="${1:-$HOME/wh/mac}"; mkdir -p "$B"
for A in arm64 x86_64; do
    cmake -G Ninja -S "$EXT/source" -B "$B/$A" -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=$A -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0 > "$B/$A.log" 2>&1 \
        && cmake --build "$B/$A" -j4 >> "$B/$A.log" 2>&1 || { echo "DYLIB BUILD FAILED ($A)"; grep -E "error" -A3 "$B/$A.log" | head -30; exit 1; }
    grep -E "warning: " "$B/$A.log" | sort -u | head -10
    strip -x -o "$B/$A.dylib" "$EXT/libGMWhisper.dylib" 2>/dev/null || exit 1
    rm "$EXT/libGMWhisper.dylib"; find "$B/$A" -name "libGMWhisper.dylib" -delete   # the next build must link and copy again
done
lipo -create "$B/arm64.dylib" "$B/x86_64.dylib" -output "$EXT/libGMWhisper.dylib" && codesign -f -s - "$EXT/libGMWhisper.dylib" 2>/dev/null
lipo -info "$EXT/libGMWhisper.dylib" | sed 's|.*/||'; ls -la "$EXT/libGMWhisper.dylib" | awk '{print $5}'
