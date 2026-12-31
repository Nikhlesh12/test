param([switch]$OpenBrowser)
$ErrorActionPreference = 'Stop'

$siteRoot = (Resolve-Path -LiteralPath $PSScriptRoot).Path
$port = 8787
$baseUrl = "http://127.0.0.1:$port/"
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $port)

try {
    $listener.Start()
} catch {
    Write-Error "Could not start the local website server at $baseUrl. Close any app already using port 8787, then try again. $($_.Exception.Message)"
    exit 1
}

Write-Host "Peopleons website is running at $baseUrl"
Write-Host 'Keep this window open while using the website. Press Ctrl+C to stop the server.'
if ($OpenBrowser) { Start-Process $baseUrl }

$mimeTypes = @{
    '.html' = 'text/html; charset=utf-8'
    '.js'   = 'text/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.svg'  = 'image/svg+xml'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.webp' = 'image/webp'
    '.ico'  = 'image/x-icon'
    '.woff' = 'font/woff'
    '.woff2' = 'font/woff2'
}

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        $stream = $client.GetStream()
        $reader = [IO.StreamReader]::new($stream, [Text.Encoding]::ASCII, $false, 1024, $true)
        $requestLine = $reader.ReadLine()
        while ($reader.ReadLine() -ne '') { }
        $requestParts = $requestLine -split ' ', 3
        $requestPath = if ($requestParts.Count -ge 2) {
            [Uri]::UnescapeDataString(([Uri]('http://localhost' + $requestParts[1])).AbsolutePath.TrimStart('/'))
        } else { '' }
        if ([string]::IsNullOrWhiteSpace($requestPath)) { $requestPath = 'index.html' }

        $candidatePath = [IO.Path]::GetFullPath((Join-Path $siteRoot $requestPath))
        $rootPrefix = $siteRoot.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
        $isInsideSite = $candidatePath.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase) -or
            $candidatePath.Equals((Join-Path $siteRoot 'index.html'), [StringComparison]::OrdinalIgnoreCase)

        $contentType = 'text/plain; charset=utf-8'
        if (-not $isInsideSite) {
            $status = '403 Forbidden'
            $body = [Text.Encoding]::UTF8.GetBytes('Forbidden')
        } elseif (Test-Path -LiteralPath $candidatePath -PathType Leaf) {
            $status = '200 OK'
            $extension = [IO.Path]::GetExtension($candidatePath).ToLowerInvariant()
            $contentType = 'application/octet-stream'
            if ($mimeTypes.ContainsKey($extension)) {
                $contentType = $mimeTypes[$extension]
            }
            $body = [IO.File]::ReadAllBytes($candidatePath)
        } elseif ([IO.Path]::GetExtension($requestPath) -eq '') {
            $status = '200 OK'
            $contentType = $mimeTypes['.html']
            $body = [IO.File]::ReadAllBytes((Join-Path $siteRoot 'index.html'))
        } else {
            $status = '404 Not Found'
            $contentType = 'text/plain; charset=utf-8'
            $body = [Text.Encoding]::UTF8.GetBytes('Not found')
        }

        $header = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $status`r`nContent-Type: $contentType`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n")
        $stream.Write($header, 0, $header.Length)
        $stream.Write($body, 0, $body.Length)
        $stream.Flush()
        $reader.Dispose()
        $client.Close()
    }
} finally {
    $listener.Stop()
}
