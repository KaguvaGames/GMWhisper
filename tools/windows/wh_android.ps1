param([string]$Out = "D:\gmwhisper_work\android", [switch]$Autotest, [switch]$PhoneMic, [int]$Jobs = 4)
# Builds the GMWhisper demo APK on this laptop, from a COPY of the project (never the repo folder).
#   powershell -ExecutionPolicy Bypass -File tools\windows\wh_android.ps1
# -PhoneMic (with -Autotest): for a real phone and a person, see tools/phone_mic.py. The APK is then called gmwhisper-phonemic-...
# -Autotest: the app runs its autotest by itself when it opens and then closes (Android has no environment variables);
#   the APK is then called gmwhisper-autotest-... Results: adb logcat, lines with GMWhisper.
# Output: <Out>\gmwhisper-demo-debugkey-<yyyyMMdd-HHmm>-<commit>.apk, a release build signed with Android's
# debug key (install it with: adb install -r <apk>).
# Toolchain (same as PO_1's tools/build_android.ps1): D:\Android\jdk17, D:\Android\sdk, and D:\Android\gm_user, a
# copy of GameMaker's user folder (licence + local_settings.json with the jdk / sdk / ndk paths), so the IDE's own
# settings stay untouched. Runtime 2024.14.4.268.
# Igor's release build stops at Gradle without a keystore ("path may not be null"): the script then removes the empty
# release signing from the generated Gradle project, signs with the debug key and runs assembleRelease itself.
$ErrorActionPreference = "Continue"  # PowerShell 5 turns a native tool's stderr into errors: failures are checked below
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$project = "$repo\source\GMWhisper_gml"
$rt = "C:\ProgramData\GameMakerStudio2\Cache\runtimes\runtime-2024.14.4.268"
$igor = "$rt\bin\igor\windows\x64\Igor.exe"
$env:JAVA_HOME = "D:\Android\jdk17"; $env:ANDROID_HOME = "D:\Android\sdk"; $env:ANDROID_SDK_ROOT = "D:\Android\sdk"
# no leftover daemon (PO_1, 2026-11-26), and a registry of its own: "gradlew --stop" anywhere else would end this build
$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false -Dorg.gradle.daemon.registry.base=$($Out.Replace('\', '/'))/gradle_registry"

$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$commit = (git -C $repo rev-parse --short HEAD 2>$null)
if (-not $commit) { $commit = "nocommit" } else { $commit = $commit.Trim() }
if (git -C $repo status --porcelain 2>$null) { $commit += "-dirty" }
$src = "$Out\src_$stamp"
New-Item -ItemType Directory -Force $src | Out-Null
robocopy $project $src /E /NFL /NDL /NJH /NJS /NP | Out-Null
$kind = "demo"
if ($Autotest)
{
    $kind = "autotest"
    $create = "$src\objects\obj_whisper_app\Create_0.gml"
    $t = [IO.File]::ReadAllText($create)
    $n = $t.Replace('os_get_config() == "Autotest"', 'true')
    if ($n -eq $t) { throw "the autotest switch is not in $create any more" }
    [IO.File]::WriteAllText($create, $n)
}
if ($PhoneMic)
{
    if (-not $Autotest) { throw "-PhoneMic needs -Autotest" }
    $kind = "phonemic"
    python "$repo\tools\phone_mic.py" $src
    if ($LASTEXITCODE -ne 0) { throw "phone_mic.py failed" }
}
$pkg = "com.kaguva.gmwhisper"

$log = "$Out\igor_$stamp.log"
Start-Process -WindowStyle Hidden "$env:ANDROID_HOME\platform-tools\adb.exe" "start-server"; Start-Sleep 3
Push-Location $src   # Igor writes output\<Project> under the folder it starts from: keep it in the copy
& $igor "-j=$Jobs" "--project=$src\GMWhisper.yyp" "--user=D:\Android\gm_user" "--runtimePath=$rt" "--cache=$src\_cache" "--temp=$src\_temp" "--config=Default" "--tf=$src\GMWhisper.apk" -- Android Package *> $log
Pop-Location
$wrong = Select-String -Path $log -Pattern "Error : gml" | Select-Object -First 5   # Igor goes on after these
if ($wrong) { throw "compile errors: $($wrong.Line -join '; ')" }
$proj = "$src\_cache\android\Default"
$gradle = "$proj\$pkg\build.gradle"
if (-not (Test-Path $gradle)) { throw "Igor made no Gradle project: see $log" }
$g = [IO.File]::ReadAllText($gradle)
$g = [regex]::Replace($g, "(?s)\tsigningConfigs \{.*?\n    \}\r?\n", "", 1)
$g = $g.Replace("signingConfig signingConfigs.release", "")
$g = $g.Replace("getIsDefault().set(true)", "getIsDefault().set(true)`n`t`t`tsigningConfig signingConfigs.debug")
[IO.File]::WriteAllText($gradle, $g)
Remove-Item "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue
& cmd /c "`"$proj\gradle\gradlew.bat`" --no-daemon -p `"$proj`" assembleRelease" *>> $log
$apk = Get-ChildItem "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $apk) { throw "No APK: see $log" }
$final = "$Out\gmwhisper-$kind-debugkey-$stamp-$commit.apk"
Copy-Item $apk $final
"APK: $final ($([math]::Round((Get-Item $final).Length/1MB, 1)) MB)"
"Log: $log"
