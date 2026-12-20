#!/bin/bash
# Runs a plan on an unpacked HTML5 export in an Edge with a real graphics card, on the Windows PC (alias windowspc). The PC serves
# the files itself: through a tunnel from a busy computer the model alone took minutes.
#     bash tools/web/run_web_pc.sh <site folder> <output folder> [query]     SERVE=threads  PLAN=other.json  EDGE_FLAGS="--disable-features=WebGPU"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; PORT=$((20000 + RANDOM % 10000)); DP=$((PORT + 10000)); S="C:\\gmx\\gmwhisper\\site_$PORT"
PS="powershell -NoProfile -ExecutionPolicy Bypass"
rm -rf "$2"; mkdir -p "$2"
scp -q "$ROOT/tools/windows/wh_edge.ps1" "$ROOT/tools/windows/wh_serve.ps1" windowspc:C:/gmx/gmwhisper/ 2>/dev/null
tar cf - -C "$1" . | ssh windowspc "cmd /c \"mkdir $S && cd /d $S && tar xf -\"" 2>/dev/null || { echo "could not copy the site"; exit 1; }
ssh windowspc "$PS -File C:\\gmx\\gmwhisper\\wh_serve.ps1 -Root $S -Port $PORT $([ "${SERVE:-}" = threads ] && echo -Threads)" > "$2/serve.log" 2>/dev/null </dev/null &
SERVER=$!
for _ in $(seq 60); do grep -q serving "$2/serve.log" && break; kill -0 $SERVER 2>/dev/null || { echo "the server did not start"; exit 1; }; sleep 0.5; done
ssh -o BatchMode=yes -L $DP:127.0.0.1:$DP windowspc "$PS -File C:\\gmx\\gmwhisper\\wh_edge.ps1 -Port $DP -Limit ${LIMIT:-1800} -Flags \"${EDGE_FLAGS:-}\"" > "$2/edge.log" 2>/dev/null </dev/null &
TUNNEL=$!
EDGE_PORT=$DP node "$ROOT/tools/web/wh_cdp.mjs" "http://localhost:$PORT/index.html${3:-}" "$2" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
for _ in $(seq 30); do kill -0 $TUNNEL 2>/dev/null || break; sleep 1; done   # it cleans up after itself
ssh windowspc "$PS -Command \"try { Invoke-WebRequest -UseBasicParsing http://localhost:$PORT/__stop | Out-Null } catch { }; Start-Sleep 1; Remove-Item -Recurse -Force $S\"" >/dev/null 2>&1
kill $SERVER $TUNNEL 2>/dev/null
exit 0
