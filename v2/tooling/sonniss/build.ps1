# Build a local review page. Keep the catalog and all recordings private.
param([string] $Library, [switch] $RenderAlternatives)
$ErrorActionPreference = 'Stop'
$output = Join-Path $PSScriptRoot '..\..\concepts\round-2\audio\private'
$catalog = Join-Path $output 'catalog.json'

function Read-SonnissRecording([IO.FileInfo] $File) {
    $reader = [IO.BinaryReader]::new($File.OpenRead())
    try {
        $wave = [Text.Encoding]::ASCII.GetString($reader.ReadBytes(12))
        if ($wave -notlike 'RIFF????WAVE') { throw "Expected RIFF WAVE in $File" }
        $format = $bytes = 0
        while ($reader.BaseStream.Position + 8 -le $File.Length) {
            $tag = [Text.Encoding]::ASCII.GetString($reader.ReadBytes(4))
            $size = $reader.ReadUInt32()
            $start = $reader.BaseStream.Position
            if ($start + $size -gt $File.Length) { throw "Incomplete chunk in $File" }
            if ($tag -eq 'fmt ') {
                $format = $reader.ReadUInt16()
                $channels = $reader.ReadUInt16()
                $rate = $reader.ReadUInt32()
                $byteRate = $reader.ReadUInt32()
                $align = $reader.ReadUInt16()
                $bits = $reader.ReadUInt16()
                if ($format -eq 65534 -and $size -ge 40) {
                    $reader.BaseStream.Position = $start + 24
                    $format = $reader.ReadUInt16()
                }
            }
            if ($tag -eq 'data') { $bytes = $size }
            if ($format -and $bytes) { break }
            $reader.BaseStream.Position = $start + $size + ($size % 2)
        }
        if (!$format -or !$bytes -or !$byteRate -or !$align -or $bytes % $align) {
            throw "Invalid WAV header in $File"
        }
        [pscustomobject]@{
            file = $File.Name
            folder = $File.Directory.Name
            url = ([uri]$File.FullName).AbsoluteUri
            secs = [math]::Round($bytes / $byteRate, 3)
            rate = $rate
            bits = $bits
            channels = $channels
            format = $format
        }
    } finally {
        $reader.Dispose()
    }
}

if ($Library) {
    $files = Get-ChildItem -LiteralPath $Library -Recurse -File -Filter '*.wav' | Sort-Object FullName
    if ($files.Count -ne 347) { throw 'Select the extracted Sonniss GDC 2026 Part 9 folder.' }
    $entries = foreach ($file in $files) { Read-SonnissRecording $file }
    New-Item -ItemType Directory -Path $output -Force | Out-Null
    $entries | ConvertTo-Json -Compress | Set-Content -LiteralPath $catalog -Encoding UTF8
}
if (!(Test-Path -LiteralPath $catalog)) { throw 'Use -Library with the extracted bundle on the first run.' }
$page = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'review.html') -Raw -Encoding UTF8
$css = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'review.css') -Raw -Encoding UTF8
$js = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'review.js') -Raw -Encoding UTF8
$json = (Get-Content -LiteralPath $catalog -Raw -Encoding UTF8).Replace('<','\u003c')
$previewIndex = Join-Path $output 'previews\index.json'
if ($RenderAlternatives) {
    $renderer = Join-Path $PSScriptRoot '..\..\concepts\round-2\tools\audio\alternatives.ps1'
    & $renderer -Catalog ($json | ConvertFrom-Json) -Directory (Join-Path $output 'previews')
}
$previews = @()
if (Test-Path -LiteralPath $previewIndex) {
    $originals = @{}
    foreach ($clip in ($json | ConvertFrom-Json)) { $originals["$($clip.folder)/$($clip.file)"] = $true }
    $seen = @{}
    $previews = @(foreach ($item in (Get-Content -LiteralPath $previewIndex -Raw -Encoding UTF8 | ConvertFrom-Json)) {
        if ($item.file -notmatch '^[a-z0-9-]+\.wav$' -or $seen[$item.file]) { throw "Invalid preview name $($item.file)" }
        $seen[$item.file] = $true
        foreach ($path in @($item.replaces) + $item.sources) {
            if (!$originals[$path]) { throw "Missing original $path" }
        }
        $wav = Read-SonnissRecording (Get-Item -LiteralPath (Join-Path $output "previews\$($item.file)"))
        $wav.url = "previews/$($item.file)"
        $wav | Add-Member -NotePropertyMembers @{
            title = $item.title
            note = $item.note
            replaces = $item.replaces
            sources = [string[]]$item.sources
        } -PassThru
    })
}
$previewJson = (ConvertTo-Json -InputObject $previews -Depth 4 -Compress).Replace('<','\u003c')
$mixTitles = [ordered]@{
    'flight-test' = 'Reactor | Movement and weapon mix'
    sole = 'Steps | Soft taps'
    boost = 'Boost | Air pulse'
    explosion = 'Operator | Rocket explosion'
    fire = 'Operator | Minigun shot'
    Revolver = 'Rogue | Pistol shot'
    overcharge = 'Overcharge | Salt flats and machinery'
    vertigo = 'Vertigo | Cliff wind and distant bells'
    freefall = 'Freefall | Night forest and mill stream'
    velocity = 'Velocity | Rail yard and passing train'
    rift = 'Rift | River and canyon wind'
    reactor = 'Reactor | Power and core hum'
    undertow = 'Undertow | Surf and squall'
    avalanche = 'Avalanche | Wind and shifting ice'
    orbit = 'Orbit | Ship interior and airlock'
    neon = 'Neon District | Rain and market crowd'
    music = 'Music | Flight'
    Shotgun = 'Shotgun'
    Sniper = 'Sniper'
    landing = 'Landing'
    grit = 'Retired | Loose ground'
    invalid = 'Menu | Soft deny'
}
$mixes = @(foreach ($name in $mixTitles.Keys) {
    $path = Join-Path $output "game\$name.wav"
    if (!(Test-Path -LiteralPath $path)) { continue }
    $wav = Read-SonnissRecording (Get-Item -LiteralPath $path)
    $wav.url = "game/$name.wav"
    $wav | Add-Member -NotePropertyName title -NotePropertyValue $mixTitles[$name].Replace('|',[char]0xb7) -PassThru
})
$mixJson = ConvertTo-Json -InputObject $mixes -Depth 3 -Compress
$reviewPath = Join-Path $output 'reviewed.json'
$reviewJson = 'null'
if (Test-Path -LiteralPath $reviewPath) {
    $reviewJson = (Get-Content -LiteralPath $reviewPath -Raw -Encoding UTF8).Replace('<','\u003c')
}
$html = $page.Replace('/* REVIEW_CSS */', $css).Replace('/* REVIEW_JS */', $js).Replace('__PREVIEWS__', $previewJson).Replace('__CATALOG__', $json).Replace('__REVIEW__', $reviewJson).Replace('__MIXES__', $mixJson)
$html | Set-Content -LiteralPath (Join-Path $output 'listen.html') -Encoding UTF8
