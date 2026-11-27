$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$folder = Split-Path -Leaf $here
$page = ([Uri]::EscapeDataString($folder) -replace '%2F','/') + '/DOTE6756-revision.html'
$localUrl = 'http://127.0.0.1:8877/' + $page
$lanIp = Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -notlike '127.*' -and $_.PrefixOrigin -ne 'WellKnown' } |
  Select-Object -First 1 -ExpandProperty IPAddress
$lanUrl = if ($lanIp) { "http://${lanIp}:8877/$page" } else { $null }
Start-Process $localUrl
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://127.0.0.1:8877/')
$shared = $false
if ($lanIp) { $listener.Prefixes.Add("http://${lanIp}:8877/") }
try {
  $listener.Start()
  $shared = [bool]$lanIp
} catch {
  $listener = New-Object System.Net.HttpListener
  $listener.Prefixes.Add('http://127.0.0.1:8877/')
  try { $listener.Start() } catch {
    Write-Host "The notes page is already available, or port 8877 is in use."
    exit 0
  }
}
Write-Host "On this PC: $localUrl"
if ($shared) {
  Write-Host "On a phone or another computer, same Wi-Fi: $lanUrl"
} else {
  Write-Host "Other devices cannot open this page yet. Windows blocked sharing it beyond this PC."
}
Write-Host "Leave this window open while you revise. Close it when you are finished."
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
    $path = Join-Path $root ($rel -replace '/','\')
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
      $ctx.Response.StatusCode = 404
      continue
    }
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $ext = [System.IO.Path]::GetExtension($path).ToLowerInvariant()
    $ctx.Response.ContentType = switch ($ext) {
      '.html' { 'text/html; charset=utf-8' }
      '.js' { 'text/javascript; charset=utf-8' }
      '.pdf' { 'application/pdf' }
      default { 'application/octet-stream' }
    }
    $ctx.Response.Headers['Accept-Ranges'] = 'bytes'
    $range = $ctx.Request.Headers['Range']
    if ($range -and $range -match 'bytes=(\d+)-(\d*)') {
      $start = [int64]$Matches[1]
      $end = if ($Matches[2] -ne '') { [int64]$Matches[2] } else { $bytes.Length - 1 }
      if ($end -ge $bytes.Length) { $end = $bytes.Length - 1 }
      $len = [int]($end - $start + 1)
      $ctx.Response.StatusCode = 206
      $ctx.Response.Headers['Content-Range'] = "bytes $start-$end/$($bytes.Length)"
      $ctx.Response.ContentLength64 = $len
      $ctx.Response.OutputStream.Write($bytes, $start, $len)
    } else {
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
  } catch {
  } finally {
    try { $ctx.Response.OutputStream.Close() } catch {}
    try { $ctx.Response.Close() } catch {}
  }
}
