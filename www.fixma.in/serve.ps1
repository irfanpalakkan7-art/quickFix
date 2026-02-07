$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:8000/')
$listener.Start()
Write-Output 'Serving at http://localhost:8000/'
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $req = $ctx.Request
  $res = $ctx.Response
  $path = [System.Web.HttpUtility]::UrlDecode($req.Url.AbsolutePath.TrimStart('/'))
  if ([string]::IsNullOrEmpty($path)) { $path = 'index.html' }
  $file = Join-Path (Get-Location) $path
  if (Test-Path $file) {
    $ext = [System.IO.Path]::GetExtension($file).ToLower()
    switch ($ext) {
      '.html' { $res.ContentType = 'text/html' }
      '.htm'  { $res.ContentType = 'text/html' }
      '.css'  { $res.ContentType = 'text/css' }
      '.js'   { $res.ContentType = 'application/javascript' }
      '.png'  { $res.ContentType = 'image/png' }
      '.jpg'  { $res.ContentType = 'image/jpeg' }
      '.jpeg' { $res.ContentType = 'image/jpeg' }
      '.svg'  { $res.ContentType = 'image/svg+xml' }
      '.json' { $res.ContentType = 'application/json' }
      default { $res.ContentType = 'application/octet-stream' }
    }
    $bytes = [System.IO.File]::ReadAllBytes($file)
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
  } else {
    $res.StatusCode = 404
    $bytes = [System.Text.Encoding]::UTF8.GetBytes('Not Found')
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
  }
  $res.Close()
}
