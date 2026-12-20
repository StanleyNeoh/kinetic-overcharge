. "$PSScriptRoot\common.ps1"
$revision = 'unknown'
if (Get-Command git -ErrorAction SilentlyContinue) {
    $description = git -C $root describe --always --dirty
    if ($LASTEXITCODE -eq 0) { $revision = $description }
}
Push-Location -LiteralPath $root
try {
    & $console --headless --script "$root\v1\tooling\shared\check_packages.gd" -- $root $revision
    if ($LASTEXITCODE) { throw 'Release verification failed.' }
} finally { Pop-Location }
