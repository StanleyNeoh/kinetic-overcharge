# Check tracker consistency. A clean run does not certify playtest results.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$index = Get-Content "$PSScriptRoot/open.md" -Raw -Encoding UTF8
$tickets = @{}
$pending = @()
foreach ($file in Get-ChildItem "$root/*/issues/*.md" -File) {
    $feature = $file.Directory.Parent.Name
    $key = "$feature/$($file.Name.Substring(0,2))"
    $body = (Get-Content $file.FullName -Raw -Encoding UTF8).Replace('**','')
    if ($body -notmatch '(?m)^Status: (needs-triage|needs-info|ready-for-agent|ready-for-human|wontfix)\s*$') {
        throw "Invalid status in $key"
    }
    $closed = $body -match '(?m)^Resolution: Closed\b'
    $discarded = $body -match '(?m)^Status: wontfix\s*$'
    if ($closed -and !$discarded -and $body -match '(?m)^- \[ \]') { throw "Unchecked criterion in $key" }
    $tickets.Add($key, @{Closed=$closed; Body=$body})
    if (!$closed) { $pending += "$feature/issues/$($file.Name)" }
}
$listed = @([regex]::Matches($index,'\(\.\./([^/]+/issues/[^)]+)\)') | ForEach-Object { $_.Groups[1].Value })
if (Compare-Object $pending $listed) { throw 'Pending links disagree with issue resolutions' }
foreach ($key in $tickets.Keys) {
    if (!$key.StartsWith('private-playtest/')) { continue }
    $line = [regex]::Match($tickets[$key].Body,'(?m)^Blocked by: (.+)').Groups[1].Value
    foreach ($match in [regex]::Matches($line,'(?:^|, )(\d\d)\b')) {
        $dependency = "private-playtest/$($match.Groups[1].Value)"
        if (!$tickets.ContainsKey($dependency)) { throw "Unknown dependency $dependency in $key" }
        if ($tickets[$key].Closed -and !$tickets[$dependency].Closed -and $tickets[$key].Body -notmatch '(?m)^Status: wontfix\s*$') {
            throw "$key closed before $dependency"
        }
    }
}
"Total $($tickets.Count), closed $($tickets.Count - $pending.Count), pending $($pending.Count)"
$pending | Group-Object { $_.Split('/')[0] } | Select-Object Name,Count
