# Starts a headless Edge with DevTools on a port, in the logged-in desktop session: one started straight from SSH runs in
# session 0 and gets no graphics card. Waits until that Edge is closed (tools/web/wh_cdp.mjs does it), then cleans up.
param([int]$Port, [string]$Flags = '', [int]$Limit = 900)
$task = "gmx_gmwhisper_edge_$Port"; $profileDir = "C:\gmx\gmwhisper\edge_$Port"
$exe = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$a = New-ScheduledTaskAction -Execute $exe -Argument "--headless=new --remote-debugging-port=$Port --user-data-dir=$profileDir --no-first-run --mute-audio --window-size=1280,720 $Flags about:blank"
$p = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive
Register-ScheduledTask -TaskName $task -Action $a -Principal $p -Force | Out-Null
Start-ScheduledTask -TaskName $task
function Get-OwnEdge { Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*edge_$Port*" } }
$t0 = Get-Date; Start-Sleep -Seconds 10
while ((Get-OwnEdge) -and ((Get-Date) - $t0).TotalSeconds -lt $Limit) { Start-Sleep -Seconds 2 }
Get-OwnEdge | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }   # only those with our own profile folder
Unregister-ScheduledTask -TaskName $task -Confirm:$false
Start-Sleep -Seconds 1
Remove-Item -Recurse -Force $profileDir -ErrorAction SilentlyContinue
'edge closed'
