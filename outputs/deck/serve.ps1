param([string]$Root, [int]$Port = 8765)
$l = New-Object Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/"); $l.Start()
$types = @{ '.html'='text/html; charset=utf-8'; '.png'='image/png'; '.css'='text/css'; '.js'='text/javascript'; '.md'='text/plain; charset=utf-8' }
$base = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/')
    if (-not $rel) { $rel = 'index.html' }
    $p = [IO.Path]::GetFullPath((Join-Path $base $rel))
    if ($p.StartsWith($base) -and (Test-Path -LiteralPath $p -PathType Leaf)) {
      $b = [IO.File]::ReadAllBytes($p)
      $t = $types[[IO.Path]::GetExtension($p)]; if ($t) { $c.Response.ContentType = $t }
      $c.Response.OutputStream.Write($b, 0, $b.Length)
    } else { $c.Response.StatusCode = 404 }
  } catch {} finally { $c.Response.Close() }
}
