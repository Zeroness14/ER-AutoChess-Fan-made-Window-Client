[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$OutputPath)
$ErrorActionPreference = 'Stop'
$site = 'https://erautochess.erworlds.app/'
$temp = Join-Path $env:RUNNER_TEMP 'erautochess-site-icon'
New-Item -ItemType Directory -Force -Path $temp | Out-Null

function Get-Attribute([string]$Tag, [string]$Name) {
    $pattern = '(?i)\b' + [regex]::Escape($Name) + '\s*=\s*(?:"([^"]*)"|''([^'']*)''|([^\s>]+))'
    $m = [regex]::Match($Tag, $pattern)
    if (-not $m.Success) { return '' }
    foreach ($i in 1..3) { if ($m.Groups[$i].Success) { return [System.Net.WebUtility]::HtmlDecode($m.Groups[$i].Value) } }
    return ''
}

Write-Host "Requesting ER AutoChess page: $site"
$response = Invoke-WebRequest -Uri $site -Headers @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131 Safari/537.36' } -TimeoutSec 45
$html = [string]$response.Content
if ([string]::IsNullOrWhiteSpace($html)) { throw 'The ER AutoChess homepage returned an empty response.' }

$candidates = [System.Collections.Generic.List[object]]::new()
foreach ($match in [regex]::Matches($html, '(?is)<link\b[^>]*>')) {
    $tag = $match.Value
    $rel = (Get-Attribute $tag 'rel').ToLowerInvariant()
    $href = Get-Attribute $tag 'href'
    if ($href -and ($rel -match 'icon')) {
        $sizes = Get-Attribute $tag 'sizes'
        $score = 0
        if ($sizes -match '(\d+)x(\d+)') { $score = [int]$Matches[1] * [int]$Matches[2] }
        $candidates.Add([pscustomobject]@{ Url = ([uri]::new([uri]$site, $href)).AbsoluteUri; Score = $score; Rel = $rel })
    }
}

foreach ($match in [regex]::Matches($html, '(?is)<link\b[^>]*>')) {
    $tag = $match.Value
    if ((Get-Attribute $tag 'rel') -match '(?i)manifest') {
        $manifestHref = Get-Attribute $tag 'href'
        if ($manifestHref) {
            try {
                $manifestUri = [uri]::new([uri]$site, $manifestHref)
                $manifestPath = Join-Path $temp 'manifest.json'
                Invoke-WebRequest -Uri $manifestUri -OutFile $manifestPath -TimeoutSec 30 -Headers @{ 'User-Agent' = 'Mozilla/5.0' }
                $manifest = Get-Content -Raw $manifestPath | ConvertFrom-Json
                foreach ($icon in $manifest.icons) {
                    if ($icon.src) {
                        $score = 0
                        if ($icon.sizes -match '(\d+)x(\d+)') { $score = [int]$Matches[1] * [int]$Matches[2] }
                        $candidates.Add([pscustomobject]@{ Url = ([uri]::new($manifestUri, $icon.src)).AbsoluteUri; Score = $score; Rel = 'manifest' })
                    }
                }
            } catch { Write-Warning "Could not read web manifest: $($_.Exception.Message)" }
        }
    }
}

foreach ($path in @('/favicon.ico', '/favicon.png', '/apple-touch-icon.png', '/android-chrome-192x192.png')) {
    $candidates.Add([pscustomobject]@{ Url = ([uri]::new([uri]$site, $path)).AbsoluteUri; Score = 0; Rel = 'fallback' })
}
$candidates = @($candidates | Sort-Object Score -Descending | Select-Object -Unique -Property Url)

$selected = $false
$index = 0
foreach ($candidate in $candidates) {
    $index++
    $download = Join-Path $temp ("candidate-{0}.bin" -f $index)
    try {
        Invoke-WebRequest -Uri $candidate.Url -OutFile $download -TimeoutSec 30 -Headers @{ 'User-Agent' = 'Mozilla/5.0' }
        $bytes = [System.IO.File]::ReadAllBytes($download)
        if ($bytes.Length -lt 16) { continue }

        if ($bytes[0] -eq 0 -and $bytes[1] -eq 0 -and $bytes[2] -eq 1 -and $bytes[3] -eq 0) {
            [System.IO.File]::WriteAllBytes($OutputPath, $bytes)
            Write-Host "Using website ICO: $($candidate.Url)"
            $selected = $true
            break
        }

        $isPng = $bytes.Length -ge 24 -and $bytes[0] -eq 137 -and $bytes[1] -eq 80 -and $bytes[2] -eq 78 -and $bytes[3] -eq 71
        if ($isPng) {
            $width = [System.Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($bytes, 16))
            $height = [System.Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($bytes, 20))
            if ($width -le 0 -or $height -le 0 -or $width -gt 256 -or $height -gt 256) { continue }
            $ico = [byte[]]::new(22 + $bytes.Length)
            $ico[0] = 0; $ico[1] = 0; $ico[2] = 1; $ico[3] = 0; $ico[4] = 1; $ico[5] = 0
            $ico[6] = if ($width -eq 256) { 0 } else { [byte]$width }
            $ico[7] = if ($height -eq 256) { 0 } else { [byte]$height }
            $ico[8] = 0; $ico[9] = 0
            [BitConverter]::GetBytes([uint16]1).CopyTo($ico, 10)
            [BitConverter]::GetBytes([uint16]32).CopyTo($ico, 12)
            [BitConverter]::GetBytes([uint32]$bytes.Length).CopyTo($ico, 14)
            [BitConverter]::GetBytes([uint32]22).CopyTo($ico, 18)
            [Array]::Copy($bytes, 0, $ico, 22, $bytes.Length)
            [System.IO.File]::WriteAllBytes($OutputPath, $ico)
            Write-Host ("Converted website PNG favicon ({0}x{1}): {2}" -f $width, $height, $candidate.Url)
            $selected = $true
            break
        }
    } catch {
        Write-Warning "Icon candidate failed ($($candidate.Url)): $($_.Exception.Message)"
    }
}

if (-not $selected) {
    throw 'Could not obtain a usable ICO or PNG favicon from the ER AutoChess website. Build stopped instead of using a substitute icon.'
}
Write-Host "Windows application icon prepared: $OutputPath" -ForegroundColor Green
