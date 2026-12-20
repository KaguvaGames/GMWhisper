#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15): GMWhisper.js for the page, and the worker in two builds in
# datafiles/whisper/web. From the laptop, Git Bash.
#     bash tools/web/build_wasm.sh [page|all]        page: only the small module
set -e
cd "$(dirname "$0")/../.."
bash tools/sync_mac.sh
cat > _dl/wasm_mac.sh <<'R'
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
export PATH=~/tools/bin:$PATH
S=~/Github/GMWhisper/source/GMWhisper_gml/extensions/GMWhisper/source; T=$S/third_party/whisper; W=~/Github/GMWhisper/tools/web; O=~/gmwhisper_wasm; mkdir -p $O/page $O/one $O/more
INC="-I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fno-rtti -fvisibility=hidden -ffunction-sections -fdata-sections"
cd $O/page; rm -f *.o *.wasm
ls $S/src/core/*.cpp $S/src/native/GMWhisper_native.cpp $S/src/web/wh_web_front.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp > list
cat > cc.sh <<X
em++ -std=c++17 $F -Wall -Wextra '-DWHISPER_VERSION="1.9.6"' $INC -c "\$1" -o "\$(basename "\$1").o"
X
xargs -P 4 -n 1 bash cc.sh < list || exit 1
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMWhisperInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o raw.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=4MB -sMAXIMUM_MEMORY=2GB -sSTACK_SIZE=512KB \
  -sEXPORTED_FUNCTIONS=_malloc,_free,_gwh_page_event,_gwh_page_broken$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections || exit 1
WO=$(find ~/tools/emsdk -name wasm-opt -type f | head -1)
$WO raw.wasm -o ../page.wasm --all-features -O2
[ "$1" = page ] && exit 0
# the worker: plain compiler calls, because emscripten needs a fifth of ggml's CMake files
worker() { # folder, flags, name
  cd $O/$1; mkdir -p o
  sed 's/@GGML_VERSION@/1.0.0/; s/@GGML_[A-Z_]*COMMIT@/0/; s/@[A-Z_]*@/0/g' $T/ggml/src/ggml-version.h.in > ggml-version.h
  local G="-O3 -DNDEBUG -msimd128 -fwasm-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -w $2 -ffile-prefix-map=$S=GMWhisper"
  local D="-DGGML_USE_CPU -DGGML_SCHED_MAX_COPIES=4 -D_GNU_SOURCE"
  local I="-I$O/$1 -I$S/src -I$S/src/engine/none -I$T/include -I$T/ggml/include -I$T/ggml/src -I$T/ggml/src/ggml-cpu"
  ls $T/ggml/src/*.c $T/ggml/src/*.cpp $T/ggml/src/ggml-cpu/*.c $T/ggml/src/ggml-cpu/*.cpp $T/ggml/src/ggml-cpu/arch/wasm/*.c $T/ggml/src/ggml-cpu/tiled/*.cpp $T/ggml/src/ggml-cpu/amx/*.cpp $S/src/core/wh_audio.cpp $S/src/core/wh_text.cpp $S/src/engine/*.cpp $S/src/web/wh_web_worker.cpp \
    | grep -v "ggml-opt\|ggml-backend-dl" | while read f; do o=o/$(echo $f | sed 's|.*/source/||; s|/|_|g').o; [ $o -nt $f ] && [ $o -nt $S/src/engine/wh_host.h ] || echo $f; done > list
  cat > cc.sh <<X
case "\$1" in *.c) C="emcc -std=c11";; *) C="em++ -std=c++17";; esac
\$C $G $D '-DWHISPER_VERSION="1.9.6"' $I -c "\$1" -o "o/\$(echo "\$1" | sed 's|.*/source/||; s|/|_|g').o"
X
  xargs -P 4 -n 1 bash cc.sh < list || return 1
  if [ "$1" = more ]; then
    # ggml starts and ends its threads for every calculation, one for each piece of a word. In a browser that takes messages between
    # workers and is slower than the calculation, so this build keeps one set of threads
    perl -0pe 's/disposable_threadpool = true;\s*struct ggml_threadpool_params ttp = ggml_threadpool_params_default\(n_threads\);\s*threadpool = ggml_threadpool_new_impl\(&ttp, cgraph, cplan\);/static struct ggml_threadpool * kept = NULL;
        if (kept && kept->n_threads < n_threads) { ggml_threadpool_free(kept); kept = NULL; }
        if (!kept) {
            struct ggml_threadpool_params ttp = ggml_threadpool_params_default(n_threads);
            ttp.poll = 1;
            kept = ggml_threadpool_new_impl(&ttp, cgraph, cplan);
        } else {
            kept->cgraph = cgraph; kept->cplan = cplan; kept->current_chunk = 0; kept->abort = -1; kept->ec = GGML_STATUS_SUCCESS;
        }
        threadpool = kept;/' $T/ggml/src/ggml-cpu/ggml-cpu.c > ggml-cpu.c
    grep -q "threadpool = kept" ggml-cpu.c || { echo "error: the change of ggml-cpu.c no longer fits"; return 1; }
    emcc -std=c11 $G $D $I -c ggml-cpu.c -o "$(ls o/*ggml-cpu_ggml-cpu.c.o)" || return 1
  fi
  em++ $G o/*.o -o glue.js --js-library $W/worker_lib.js -sMODULARIZE -sEXPORT_NAME=GMWhisperModule -sENVIRONMENT=worker -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=64MB \
    -sMAXIMUM_MEMORY=4GB -sSTACK_SIZE=4MB -sFILESYSTEM=0 -sEXPORTED_FUNCTIONS=_malloc,_free,_gwh_worker_do,_gwh_worker_idle,_gwh_worker_cancel -sEXPORTED_RUNTIME_METHODS=HEAPU8 -sINCOMING_MODULE_JS_API=locateFile,mainScriptUrlOrBlob,print,printErr,onAbort,instantiateWasm $3 -Wl,--gc-sections || return 1
  sed "s/glue\.wasm/$4.wasm/g" glue.js > ../$4.js; cat $W/worker.js >> ../$4.js; cp glue.wasm ../$4.wasm
}
worker one "" "" gmwhisper || exit 1
worker more "-pthread" "-sPTHREAD_POOL_SIZE=8 -sDEFAULT_PTHREAD_STACK_SIZE=4MB" gmwhisper_threads || exit 1
cd $O; ls -la *.js *.wasm
R
scp -q _dl/wasm_mac.sh macmini:/tmp/gmwhisper_wasm_mac.sh
ssh macmini "~/tools/heavy.sh bash /tmp/gmwhisper_wasm_mac.sh ${1:-all} </dev/null; echo EXIT \$?" 2>&1 | grep -v "^\*\*" | tee _dl/wasm.log | grep -E "error|warning|undefined|EXIT|gmwhisper|page.wasm" | head -40
tail -1 _dl/wasm.log | grep -q "EXIT 0" || exit 1
scp -q macmini:gmwhisper_wasm/page.wasm _dl/ 2>/dev/null
D=source/GMWhisper_gml/datafiles/whisper/web; mkdir -p $D
[ "${1:-all}" = page ] || scp -q 'macmini:gmwhisper_wasm/gmwhisper*' $D/ 2>/dev/null
python tools/web/make_web.py _dl/page.wasm; ls -la $D
