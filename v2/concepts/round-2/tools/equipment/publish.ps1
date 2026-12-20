# Package only a complete review capture. Run at repository root.
$ErrorActionPreference = 'Stop'
$source = 'build/ink-equipment'
$gear = 'v2/concepts/round-2/equipment'
$proof = 'v2/docs/round-2/studies/equipment'
$items = 'sniper','launcher','revolver','shotgun','minigun','katana','grapple','sentry','beacon','coin','hammer'
$log = Get-Content -LiteralPath "$source/review.log" -Raw
if ($log -match 'ERROR' -or $log -notmatch 'Equipment review PASS 11') { throw 'Review failed' }
foreach ($key in $items) {
    $frames = 0..47 | ForEach-Object { "$source/$key-turn{0:d2}.png" -f $_ }
    magick -delay 8 -loop 0 @frames -resize 800x450 -quality 86 "$gear/$key.webp"
    if ($LASTEXITCODE) { throw "Turn failed for $key" }
    Copy-Item -LiteralPath "$source/$key.png" -Destination "$proof/$key.png"
}
Copy-Item -LiteralPath "$source/handle.png" -Destination "$proof/handle.png"
$still = $items | ForEach-Object { "$source/$_.png" }
$still += "$source/handle.png"
magick montage @still -tile 3x4 -background '#10141b' -geometry 640x360+2+2 "$proof/models.png"
if ($LASTEXITCODE) { throw 'Model sheet failed' }
$views = foreach ($key in 'launcher','revolver','shotgun','minigun','katana','grapple') {
    "$source/$key-ready.png"
    "$source/$key-aim.png"
}
magick montage @views -tile 2x6 -background '#10141b' -geometry 800x450+2+2 "$proof/cameras.png"
if ($LASTEXITCODE) { throw 'Camera sheet failed' }
Copy-Item -LiteralPath "$source/sniper-ready.png" -Destination "$proof/sniper-ready.png"
$guns = foreach ($key in 'launcher','minigun','revolver','shotgun','sniper') {
    "$source/$key-inspect.png"
    "$source/$key-ready.png"
}
magick montage @guns -tile 2x5 -background '#10141b' -geometry 960x540+2+2 "$proof/firearms.png"
if ($LASTEXITCODE) { throw 'Firearm sheet failed' }
