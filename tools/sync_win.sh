#!/bin/bash
# Copies the repo (without build outputs) to the Windows PC (C:\gmx\gmwhisper\GMWhisper).
# The big downloads are not copied every time: run tools/fetch_whisper.sh there once.
# Usage: tools/sync_win.sh [script under tools/windows to run there, e.g. wh_build.ps1 or wh_task.ps1]
set -e
cd "$(dirname "$0")/../.."
TAR="$(cygpath -u "${TMP:-/tmp}")/gmwhisper_sync.tar"
tar cf "$TAR" --exclude=out --exclude=_dl --exclude='*.zip' --exclude='*.dylib' --exclude='*.so' --exclude=extra --exclude='*.dll' --exclude=iOSSourceFromMac GMWhisper
ssh windowspc 'if not exist C:\gmx\gmwhisper mkdir C:\gmx\gmwhisper' >/dev/null 2>&1
scp -q "$TAR" windowspc:C:/gmx/gmwhisper/gmwhisper.tar
ssh windowspc 'cd C:\gmx\gmwhisper && tar xf gmwhisper.tar' 2>/dev/null
[ -n "${1:-}" ] && ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\gmx\gmwhisper\GMWhisper\tools\windows\\$1" 2>/dev/null \
  | grep -v '^\*\*\*\*\|^Windows PowerShell\|^Start time\|^Username\|^RunAs\|^Configuration\|^Machine\|^Host Application\|^Process ID\|^PS\|^BuildVersion\|^CLRVersion\|^WSManStack\|^SerializationVersion\|^Transcript\|^End time'
exit 0
