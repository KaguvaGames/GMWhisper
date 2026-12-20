#!/bin/bash
# Builds the GMWhisper demo for HTML5 (Igor), serves it and runs the autotest in headless Edge:
# plan_autotest.json. Laptop (Windows, Git Bash):  bash tools/web/run_web.sh [work folder]
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmwhisper_web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
if [ -z "${NOBUILD:-}" ]; then   # NOBUILD=1: run the last build again
echo "== build"
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
    -Project "$(cygpath -w "$ROOT/source/GMWhisper_gml/GMWhisper.yyp")" -Out "$WIN_WORK"
[ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
grep -aiE "error : gml|Error: " <(tr -d "\000" < "$WORK/build.log") && { echo "COMPILE ERRORS"; exit 1; }
fi
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/tools/web/serve.py" "$WORK/site" $PORT ${SERVE:-} > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"
echo "== run (port $PORT, output $RUN)"
node "$ROOT/tools/web/wh_cdp.mjs" "http://127.0.0.1:$PORT/index.html?autotest=${AUTOTEST:-1}" "$RUN" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
kill $SERVER 2>/dev/null
grep -E "GMWhisper |[exception]|\[exception\]|\[timeout\]|\[eval\]|Unhandled|\[cdp-error\]" "$RUN/console.txt"
