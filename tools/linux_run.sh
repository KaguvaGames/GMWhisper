#!/bin/bash
# Builds libGMWhisper.so in the Ubuntu VM (ssh ubuntuvm; its 22.04 area, so that it also loads there), brings it here,
# then compiles the demo for Linux and runs its autotest on the VM's desktop. Result in _dl/linux.log.
#     bash tools/linux_run.sh [build|run]        (or its parts: lib = the library, game = compile and copy, test = run)
cd "$(dirname "$0")/.."
X=source/GMWhisper_gml/extensions/GMWhisper
P="${1:-build}"
if [ $P = build ] || [ $P = lib ]; then
    tar cf - -C "$X" --exclude=out source | ssh ubuntuvm 'mkdir -p ~/Github/GMWhisper/ext && cd ~/Github/GMWhisper/ext && tar xf - 2>/dev/null'
    ssh ubuntuvm 'cd ~/Github/GMWhisper/ext/source && touch src/*/*.cpp && jammy cmake --preset linux-clang-x64-release </dev/null 2>&1 | grep -i "error" ; jammy cmake --build --preset linux-clang-x64-release -j3 </dev/null 2>&1 | grep -E "error|warning:|Linking|Copying" | head -30; ls -la ..'
    scp -q ubuntuvm:Github/GMWhisper/ext/libGMWhisper.so "$X/" || exit 1
    [ $P = lib ] && exit 0
fi
if [ $P != test ]; then
bash "${GM_LINUX:?set it to your script that builds a GameMaker project for Linux}" source/GMWhisper_gml/GMWhisper.yyp gmwhisper || exit 1
grep -a "Error : gml" ${GM_LINUX_OUT:-/tmp}/gmwhisper/compile.log && { echo "COMPILE ERRORS"; exit 1; }
[ $P = game ] && exit 0
fi
ssh ubuntuvm 'LXRUN_TIMEOUT='${LIMIT:-1200}' lxrun gmwhisper GMWHISPER_AUTOTEST=1 </dev/null' > _dl/linux.log 2>&1
grep -v "^PASS" _dl/linux.log
timeout 60 scp -q 'ubuntuvm:.config/GMWhisper/gmwhisper_autotest_*.png' _dl/ 2>/dev/null
