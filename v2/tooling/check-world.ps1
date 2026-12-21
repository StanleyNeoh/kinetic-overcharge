param([Parameter(Mandatory)][ValidatePattern('^[a-z-]+$')][string]$Map, [switch]$Survey)
$ErrorActionPreference='Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$check = "$root\build\ink-game\worlds\$Map"
New-Item -Force -ItemType Directory -Path "$check\district\worlds","$check\profile" | Out-Null
Copy-Item -LiteralPath "$root\v2\game\district\site.gd","$root\v2\game\district\flights.gd" -Destination "$check\district" -Force
Copy-Item -LiteralPath "$root\v2\game\district\worlds\$Map.gd" -Destination "$check\district\worlds" -Force
Copy-Item -LiteralPath "$root\v2\game\tests\world.gd" -Destination $check -Force
Set-Content -Encoding Ascii -LiteralPath "$check\project.godot" -Value @('config_version=5','[physics]','3d/physics_engine="GodotPhysics3D"')
$old = $env:APPDATA
try {
    $env:APPDATA = "$check\profile"
    $extra = @()
    if ($Survey) { $extra += '--survey' }
    & "$root\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe" --headless --path $check --log-file "$check\check.log" --quit-after 100 --script res://world.gd -- $Map @extra
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path "$check\check.log" -Quiet -Pattern 'WORLD CHECK errors=0')) {throw "Map verification failed. Inspect $check\check.log"}
} finally { $env:APPDATA = $old }
