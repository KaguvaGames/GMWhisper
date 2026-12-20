# Builds GMWhisper.dll with CMake (Visual Studio 2022 generator). Usage: wh_build.ps1 -Root <repo folder>
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
$env:MSBUILDDISABLENODEREUSE = '1'  # helper processes that stay would keep the SSH session open
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
Set-Location "$Root\source\GMWhisper_gml\extensions\GMWhisper\source"
cmake --preset win-x64-release 2>&1 | Select-Object -Last 6
# Into a variable first: "Select-Object -First" on the running build would stop it in the middle and leave the compiler behind
$log = cmake --build --preset win-x64-release 2>&1 | Out-String -Stream -Width 400
$log | Select-String -Pattern 'error|-> |Build succeeded|FAILED' | Select-Object -First 60
"warnings: $(@($log | Select-String -Pattern 'warning C').Count)"
# which files and which numbers: "12 scr.cpp C4100"
$log | Select-String -Pattern '([^\\/(]+)\(\d+[^)]*\)\s*: warning (C\d+)' | ForEach-Object { "$($_.Matches[0].Groups[1].Value) $($_.Matches[0].Groups[2].Value)" } | Group-Object | Sort-Object Count -Descending | Select-Object -First 20 | ForEach-Object { "  $($_.Count) $($_.Name)" }
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
