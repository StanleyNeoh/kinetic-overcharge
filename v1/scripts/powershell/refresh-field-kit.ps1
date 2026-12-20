. "$PSScriptRoot\common.ps1"
$destination = Join-Path $root 'v1\docs\v1.0\field-kit'
foreach ($folder in 'audio','captures') {
    [void][IO.Directory]::CreateDirectory((Join-Path $destination $folder))
}
$previous = $env:APPDATA
try {
    $env:APPDATA = (New-Item -ItemType Directory -Force (Join-Path $root 'build/field-kit-profile')).FullName
    $check = Start-GodotCheck 'field-kit' @('--audio-driver','Dummy','--position','-2000,-1500',
        '--quit-after','300','--script','res://tests/field_kit.gd','--','--field-kit',$destination) -Rendered
    Wait-GodotCheck $check 'FIELD KIT COMPLETE' 120
} finally {
    $env:APPDATA = $previous
}
Write-Host "Open $destination\index.html"