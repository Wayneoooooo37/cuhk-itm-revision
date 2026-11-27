$ErrorActionPreference = 'Stop'
$port = 8765
$root = Split-Path $PSScriptRoot -Parent
$page = "http://127.0.0.1:$port/CUHK%20ITM%20MSc/revision.html"

function Test-PortOpen {
  $tcp = New-Object System.Net.Sockets.TcpClient
  try {
    $wait = $tcp.BeginConnect('127.0.0.1', $port, $null, $null)
    $open = $wait.AsyncWaitHandle.WaitOne(400, $false) -and $tcp.Connected
    return [bool]$open
  } catch {
    return $false
  } finally {
    $tcp.Close()
  }
}

if (Test-PortOpen) {
  Start-Process $page
  exit 0
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$port/")
$listener.Start()
Write-Host "DOTE 5110 revision is running. Leave this window open while you study."
Write-Host $page
Start-Process $page

$types = @{
  '.html' = 'text/html; charset=utf-8'
  '.pdf'  = 'application/pdf'
}

while ($listener.IsListening) {
  $ctx = $null
  try {
    $ctx = $listener.GetContext()
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
    if ([string]::IsNullOrWhiteSpace($rel)) { $rel = 'CUHK ITM MSc/revision.html' }
    $rel = ($rel -replace '/', '\')
    if ($rel.Contains('..')) { throw 'Rejected path.' }
    $path = Join-Path $root $rel
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $ext = [IO.Path]::GetExtension($path).ToLowerInvariant()
      if ($types.ContainsKey($ext)) { $ctx.Response.ContentType = $types[$ext] }
      else { $ctx.Response.ContentType = 'application/octet-stream' }
      $ctx.Response.Headers.Add('Cache-Control', 'no-cache')
      if ($ctx.Request.HttpMethod -eq 'HEAD') {
        $ctx.Response.ContentLength64 = (Get-Item -LiteralPath $path).Length
      } else {
        $bytes = [IO.File]::ReadAllBytes($path)
        $ctx.Response.ContentLength64 = $bytes.Length
        $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
      }
    } else {
      $ctx.Response.StatusCode = 404
    }
  } catch {
    if ($ctx) {
      try { $ctx.Response.StatusCode = 500 } catch {}
    }
  } finally {
    if ($ctx) {
      try { $ctx.Response.Close() } catch {}
    }
  }
}
