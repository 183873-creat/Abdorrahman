$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:5500/")
$l.Start()
Write-Host "Site: http://localhost:5500  (close this window to stop)"
Start-Process "http://localhost:5500/index.html"
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    $name = [IO.Path]::GetFileName($c.Request.Url.LocalPath)
    if (-not $name) { $name = "index.html" }
    $file = Join-Path $PSScriptRoot $name
    if (($name -like "*.html") -and (Test-Path -LiteralPath $file)) {
      $bytes = [IO.File]::ReadAllBytes($file)
      $c.Response.ContentType = "text/html; charset=utf-8"
      $c.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else { $c.Response.StatusCode = 404 }
    $c.Response.Close()
  } catch {}
}
