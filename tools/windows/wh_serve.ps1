# Serves a folder on http://localhost:<port>/ until /__stop is asked for or the time is up. -Threads adds the two headers
# that browsers want before a page may use threads.
param([string]$Root, [int]$Port, [switch]$Threads, [int]$Limit = 1900)
$types = @{ '.html' = 'text/html'; '.js' = 'text/javascript'; '.wasm' = 'application/wasm'; '.json' = 'application/json'; '.css' = 'text/css'; '.png' = 'image/png'; '.ogg' = 'audio/ogg' }
$Root = (Resolve-Path $Root).Path.TrimEnd('\') + '\'
$l = New-Object System.Net.HttpListener; $l.Prefixes.Add("http://localhost:$Port/"); $l.Start(); 'serving'
$end = (Get-Date).AddSeconds($Limit); $wait = $l.BeginGetContext($null, $null)
while ((Get-Date) -lt $end) {
    if (-not $wait.AsyncWaitHandle.WaitOne(500)) { continue }
    $c = $l.EndGetContext($wait); $wait = $l.BeginGetContext($null, $null); $r = $c.Response
    try {
        $path = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath)
        if ($path -eq '/__stop') { $r.Close(); break }
        if ($path.EndsWith('/')) { $path += 'index.html' }
        $file = [IO.Path]::GetFullPath((Join-Path $Root $path.TrimStart('/')))
        if ($Threads) { $r.AddHeader('Cross-Origin-Opener-Policy', 'same-origin'); $r.AddHeader('Cross-Origin-Embedder-Policy', 'require-corp') }
        $r.AddHeader('Cache-Control', 'no-store')
        if (-not $file.StartsWith($Root) -or -not (Test-Path -LiteralPath $file -PathType Leaf)) { $r.StatusCode = 404 }
        else {
            $t = $types[[IO.Path]::GetExtension($file).ToLower()]; $r.ContentType = $(if ($t) { $t } else { 'application/octet-stream' })
            $b = [IO.File]::ReadAllBytes($file); $r.ContentLength64 = $b.Length
            if ($c.Request.HttpMethod -ne 'HEAD') { $r.OutputStream.Write($b, 0, $b.Length) }
        }
        $r.Close()
    } catch { }  # the browser went away
}
$l.Stop(); 'server closed'
