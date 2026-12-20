#!/bin/bash
# Regenerates the extgen glue on the Mac mini (extgen runs there: ~/tools/extgen/extgen) and copies the generated
# files back. Run from Git Bash on the laptop:   bash tools/extgen.sh
# Sends spec.gmidl, config.json and the extension .yy; brings back only generated files (never src/ or the hand-written
# Java / JS), then fixes ExtensionCore for HTML5 and refreshes the .yy files (tools/gen_project.py).
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE='~/Github/GMWhisper'
EXT=source/GMWhisper_gml/extensions/GMWhisper
cd "$ROOT"
tar cf - "$EXT/source/spec.gmidl" "$EXT/source/config.json" "$EXT/GMWhisper.yy" "$EXT/GMWhisper.ext" |
    ssh -o BatchMode=yes macmini "mkdir -p $REMOTE && cd $REMOTE && tar xf - && mkdir -p docs source/GMWhisper_gml/scripts/GMWhisper_API source/GMWhisper_gml/scripts/ExtensionCore_api && cd $EXT/source && ~/tools/extgen/extgen --config config.json | tail -15"
ssh -o BatchMode=yes macmini "cd $REMOTE && tar cf - $EXT/source/code_gen $EXT/source/CMakeLists.txt $EXT/source/CMakePresets.json \
    $EXT/source/cmake $EXT/source/extgen.schema.json $EXT/source/config.json $EXT/AndroidSource/Java/code_gen \
    $EXT/injections $EXT/GMWhisper.yy source/GMWhisper_gml/scripts/GMWhisper_API/GMWhisper_API.gml \
    source/GMWhisper_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml docs/extgen_docs.js" | tar xf -
perl tools/patch_extcore_web.pl source/GMWhisper_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/patch_callbacks_web.py

perl tools/mac/patch_ios_min.pl source/GMWhisper_gml/extensions/GMWhisper/source/cmake/apple_mobile/extgen_xcframework_package.cmake
python tools/gen_project.py
