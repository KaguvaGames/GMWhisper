#!/bin/bash
# Compiles the native library on the Mac, only to see the errors:  bash tools/mac/wh_check.sh
export PATH="$HOME/tools/bin:$PATH"
cd "$(dirname "$0")/../../source/GMWhisper_gml/extensions/GMWhisper/source"
touch src/*/*.cpp
cmake --preset macos-release > /tmp/wh_cmake.log 2>&1 && cmake --build --preset macos-release >> /tmp/wh_cmake.log 2>&1
grep -E "error|warning" -A4 /tmp/wh_cmake.log | head -${1:-60}
tail -3 /tmp/wh_cmake.log; ls -la ../libGMWhisper.dylib
