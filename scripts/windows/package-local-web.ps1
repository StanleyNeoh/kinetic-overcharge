# Package a single-threaded Godot web export for local play and itch.io.
param(
    [Parameter(Mandatory)][string]$SourceDirectory,
    [Parameter(Mandatory)][string]$Destination
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$source = (Get-Item -LiteralPath $SourceDirectory).FullName
$destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if ([IO.Path]::GetExtension($destinationPath) -ne '.zip') { throw 'Expected a ZIP destination.' }

function Read-WebAssetBase64([string]$Name) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path $source $Name))
    if (!$bytes.Length) { throw "Empty web export file $Name" }
    [Convert]::ToBase64String($bytes)
}

$html = [IO.File]::ReadAllText("$source\index.html")
$loader = [IO.File]::ReadAllText("$source\index.js")
if (!$html.Contains('const GODOT_THREADS_ENABLED = false;') -or
    !$html.Contains('<script src="index.js"></script>') -or
    !$loader.Contains('return fetch(file).then(')) {
    throw 'Expected a single-threaded Godot 4.8 web export.'
}

# Local pages cannot fetch sibling files. Adapt only the Godot preloader,
# leaving network requests made by the game and browser APIs unchanged.
$loader = $loader.Replace('return fetch(file).then(', 'return readGameAsset(file).then(')
# Chrome exposes the service worker API on file URLs but rejects registration queries.
$loader = $loader.Replace('if("serviceWorker"in navigator', 'if(location.protocol!=="file:"&&"serviceWorker"in navigator')
foreach ($suffix in 'audio.worklet.js','audio.position.worklet.js') {
    $path = '`${loadPath}.' + $suffix + '`'
    if (!$loader.Contains($path)) { throw "Missing Godot worklet path for $suffix" }
    $audio = Read-WebAssetBase64 "index.$suffix"
    $loader = $loader.Replace($path, "'data:text/javascript;base64,$audio'")
}
foreach ($name in 'index.png','index.icon.png','index.apple-touch-icon.png') {
    $html = $html.Replace('"' + $name + '"', '"data:image/png;base64,' + (Read-WebAssetBase64 $name) + '"')
}
$css = [IO.File]::ReadAllText("$source\startup.css").Replace('Downloading game','Loading game')
$html = $html.Replace('<link rel="stylesheet" href="startup.css">', "<style>$css</style>")
foreach ($name in 'room-code.js','pointer.js','index.js') {
    $tag = '<script src="' + $name + '"></script>'
    if (!$html.Contains($tag)) { continue }
    $script = if ($name -eq 'index.js') { $loader } else { [IO.File]::ReadAllText("$source\$name") }
    if ($script -match '</script') { throw "Cannot inline $name safely" }
    $html = $html.Replace($tag, "<script>`n$script`n</script>")
}
if ($html -match '<script\s+src=|<link rel="stylesheet" href="startup.css">') {
    throw 'Unexpected external script or stylesheet in local build.'
}

$reader = @'
<script>
async function readGameAsset(file) {
    const element = document.getElementById(file);
    if (!element) throw new Error('Missing embedded game file ' + file);
    const bytes = Uint8Array.fromBase64
        ? Uint8Array.fromBase64(element.textContent)
        : Uint8Array.from(atob(element.textContent), c => c.charCodeAt(0));
    const type = file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
    return new Response(bytes, { headers: { 'Content-Type': type } });
}
</script>
'@
$position = $html.IndexOf('</head>')
if ($position -lt 0) { throw 'Missing HTML head' }
$temp = "$destinationPath.$([guid]::NewGuid().ToString('N')).tmp"
try {
    $zip = [IO.Compression.ZipFile]::Open($temp, 'Create')
    try {
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "$source\Godot-Licenses.txt", 'Godot-Licenses.txt')
        $writer = [IO.StreamWriter]::new($zip.CreateEntry('index.html').Open())
        try {
            $writer.Write($html.Substring(0, $position))
            $writer.Write($reader)
            foreach ($name in 'index.wasm','index.pck') {
                $writer.Write('<script type="application/octet-stream" id="' + $name + '">')
                $writer.Write((Read-WebAssetBase64 $name))
                $writer.Write('</script>')
            }
            $writer.Write($html.Substring($position))
        } finally { $writer.Dispose() }
    } finally { $zip.Dispose() }
    Move-Item -LiteralPath $temp -Destination $destinationPath -Force
    $hash = (Get-FileHash -LiteralPath $destinationPath).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText("$destinationPath.sha256", "$hash  $([IO.Path]::GetFileName($destinationPath))`n")
    Write-Host "Browser ZIP for local play and itch.io in $destinationPath"
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
}
