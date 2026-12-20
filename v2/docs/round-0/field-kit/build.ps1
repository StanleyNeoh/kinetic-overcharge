# Rebuild the offline catalogue after editing world briefs.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$entries = foreach ($line in Get-Content "$root/README.md" -Encoding UTF8) {
    if ($line -notmatch '^\| \[(.+?)\]\(([^)]+/worlds/([^/]+)/README\.md)\) \| (.+?) \| (.+?) \|') { continue }
    $item = [ordered]@{name=$Matches[1]; slug=$Matches[3]; title=$Matches[4]; era=$Matches[5]}
    $brief = Get-Content -LiteralPath (Join-Path $root $Matches[2]) -Raw -Encoding UTF8
    foreach ($part in [regex]::Matches($brief, '(?ms)^#{2,3} ([^\r\n]+)\r?\n(.*?)(?=^##|\z)')) {
        $item[$part.Groups[1].Value] = $part.Groups[2].Value.Trim()
    }
    if (!$item['Equipment direction'] -or !$item['Rogue']) { throw $item.slug }
    [pscustomobject]$item
}
if ($entries.Count -ne 15) { throw "Unexpected world count" }
'const worlds = ' + (ConvertTo-Json -InputObject @($entries) -Depth 4) + ';' | Set-Content "$PSScriptRoot/worlds.js" -Encoding UTF8
