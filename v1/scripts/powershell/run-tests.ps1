param([Parameter(Mandatory)][string[]]$Suites)
. "$PSScriptRoot\common.ps1"
$profiles = Join-Path $root ("build\test-profiles-" + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($profiles)
$previous = $env:KO_BUILD
Push-Location -LiteralPath $root
try {
    Initialize-GodotProject
    $env:KO_BUILD = 'unknown'
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $revision = git -C $root describe --always --dirty
        if ($LASTEXITCODE -eq 0) { $env:KO_BUILD = $revision }
    }
    & $console --headless --script "$root\v1\tooling\shared\tests.gd" -- $root $game $logs $profiles @Suites
    if ($LASTEXITCODE) { throw "Test run failed. See $logs" }
} finally {
    Pop-Location
    $env:KO_BUILD = $previous
    Remove-Item -LiteralPath $profiles -Recurse -Force
}
