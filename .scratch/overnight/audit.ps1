# Check tracker consistency. A clean run does not certify playtest results.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$index = Get-Content "$PSScriptRoot/open.md" -Raw -Encoding UTF8
$tickets = @{}
$pending = @()
$retired = 0
$local = 0
$consolidated = 0
$final = Get-Item "$root/private-playtest/issues/45-final-playtest.md"
$playtest = Get-Content $final.FullName -Raw -Encoding UTF8
foreach ($file in Get-ChildItem "$root/*/issues/*.md" -File) {
    $feature = $file.Directory.Parent.Name
    $key = "$feature/$($file.Name.Substring(0,2))"
    $body = (Get-Content $file.FullName -Raw -Encoding UTF8).Replace('**','')
    if ($body -notmatch '(?m)^Status: (needs-triage|needs-info|ready-for-agent|ready-for-human|wontfix)\s*$') {
        throw "Invalid status in $key"
    }
    $closed = $body -match '(?m)^Resolution: Closed\b'
    $discarded = $body -match '(?m)^Status: wontfix\s*$'
    if ($discarded -and $closed) { $retired++ }
    if ($body -match '(?m)^Resolution: Closed (locally|as consolidated)\b') {
        if ($Matches[1] -eq 'locally') { $local++ } else { $consolidated++ }
        $source = if ($feature -eq 'private-playtest') { $file.Name } else { "../../$feature/issues/$($file.Name)" }
        $target = if ($feature -eq 'private-playtest') { $final.Name } else { "../../private-playtest/issues/$($final.Name)" }
        if (!$playtest.Contains("]($source)") -or !$body.Contains("]($target)")) { throw "Missing playtest link for $key" }
    }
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
$accepted = $tickets.Count - $pending.Count - $retired - $local - $consolidated
"$($tickets.Count) tickets, $accepted accepted, $local locally verified, $consolidated consolidated, $retired retired, $($pending.Count) pending"
$pending | Group-Object { $_.Split('/')[0] } | Select-Object Name,Count
