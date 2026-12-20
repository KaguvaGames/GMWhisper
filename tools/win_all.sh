#!/bin/bash
# Builds GMWhisper.dll on the Windows PC, brings it here, then runs the demo's autotest there and its screenshots back to _dl/.
cd "$(dirname "$0")/.."
bash tools/sync_win.sh wh_build.ps1 | grep -iE "error|warning|FAILED|GMWhisper.dll "
scp -q windowspc:C:/gmx/gmwhisper/GMWhisper/source/GMWhisper_gml/extensions/GMWhisper/GMWhisper.dll source/GMWhisper_gml/extensions/GMWhisper/ 2>/dev/null
bash tools/sync_win.sh wh_task.ps1 > _dl/win.log 2>&1
timeout 60 scp -q 'windowspc:C:/gmx/gmwhisper/work/out/gmwhisper_autotest_*' _dl/ 2>/dev/null
grep -v "^PASS\|^SUM" _dl/win.log
