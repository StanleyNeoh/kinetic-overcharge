# Rebuild contact sheets from checked-in inputs. Intermediate frames are optional.
[CmdletBinding()]
param([switch]$IncludeFrames)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath "$PSScriptRoot/../../../../..").Path
$ink = Join-Path $repo 'v2/concepts/round-2'
$studio = Join-Path $repo 'v2/concepts/round-1'
$build = Join-Path $repo 'build'
$out = Join-Path $build 'field-review'
[void][IO.Directory]::CreateDirectory($out)
function Write-StudySheet([string]$Name, [string]$Layout, [string]$Tile, [string[]]$Images) {
    foreach ($image in $Images) {
        if (!(Test-Path -LiteralPath $image -PathType Leaf)) { throw "Missing $image" }
    }
    $file = Join-Path $out "$Name.png"
    & magick montage @Images -background '#10141b' -tile $Layout -geometry "$Tile+3+3" -depth 8 $file
    if ($LASTEXITCODE -or !(Test-Path -LiteralPath $file)) { throw "Montage failed for $Name" }
    Write-Output $file
}
$study = "$PSScriptRoot/../ink-02"
Write-StudySheet 'builds' '1x2' '1100x610' @("$study/body-before.png", "$ink/characters/trio/ink-02.png")
Write-StudySheet 'nape-detail' '2x1' '315x392' @("$PSScriptRoot/lock-before.png", "$PSScriptRoot/lock-after.png")
$rows = foreach ($pilot in 'hacker','operator','rogue') {
    "$studio/characters/$pilot/portrait-01.png"
    "$ink/characters/$pilot/ink-02/portrait.png"
}
Write-StudySheet 'studio-and-ink' '2x3' '460x460' $rows
foreach ($pilot in 'hacker','operator','rogue') {
    $actor = "$ink/characters/$pilot"
    Write-StudySheet "$pilot-likeness" '1x2' '1300x434' @("$actor/references/turnaround.png", "$actor/ink-02/profiles.png")
    if ($IncludeFrames) {
        foreach ($kind in 'bust','turn') {
            $frames = foreach ($frame in 0,6,12,18,24,30,36,42) {
                Join-Path "$build/$pilot-orbit" ('{0}{1:00}.png' -f $kind,$frame)
            }
            Write-StudySheet "$pilot-$kind" '4x2' '360x360' $frames
        }
    }
}
