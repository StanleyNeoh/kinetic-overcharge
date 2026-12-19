# Rebuild the offline catalogue after editing world briefs.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$entries = foreach ($line in Get-Content "$root/README.md" -Encoding UTF8) {
    if ($line -notmatch '^\| \[(.+?)\]\(worlds/([^/]+)/README.md\) \| (.+?) \| (.+?) \|') { continue }
    $item = [ordered]@{name=$Matches[1]; slug=$Matches[2]; title=$Matches[3]; era=$Matches[4]}
    $brief = Get-Content "$root/worlds/$($item.slug)/README.md" -Raw -Encoding UTF8
    foreach ($part in [regex]::Matches($brief, '(?ms)^#{2,3} ([^\r\n]+)\r?\n(.*?)(?=^##|\z)')) {
        $item[$part.Groups[1].Value] = $part.Groups[2].Value.Trim()
    }
    if (!$item['Equipment direction'] -or !$item['Rogue']) { throw $item.slug }
    [pscustomobject]$item
}
if ($entries.Count -ne 15) { throw "Unexpected world count" }
'const worlds = ' + (ConvertTo-Json -InputObject @($entries) -Depth 4) + ';' | Set-Content "$PSScriptRoot/worlds.js" -Encoding UTF8
