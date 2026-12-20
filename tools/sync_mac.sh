#!/bin/bash
# Copies the repo (without build outputs) to the Mac mini (~/Github/GMWhisper) and optionally runs a command there.
# Usage: tools/sync_mac.sh [command to run in ~/Github/GMWhisper, e.g. "bash tools/mac/wh_run_mac.sh"]
# The big downloads are not copied every time: run tools/fetch_whisper.sh there once.
set -e
cd "$(dirname "$0")/../.."
tar cf - --exclude=out --exclude=_dl --exclude=.git --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude=extra --exclude=iOSSourceFromMac GMWhisper | ssh macmini 'mkdir -p ~/Github && cd ~/Github && tar xf - 2>/dev/null' 2>/dev/null
[ -n "${1:-}" ] && ssh macmini "cd ~/Github/GMWhisper && $1" 2>&1 | grep -v '^\*\* '
exit 0
