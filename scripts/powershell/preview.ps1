. "$PSScriptRoot\common.ps1"
Initialize-GodotProject
$stage = Join-Path $root ("build\preview-" + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($stage)
try {
    $check = Start-GodotCheck 'preview' @('--rendering-driver','opengl3','--audio-driver','Dummy','--write-movie',"$stage\frame.png",'--quit-after','5') -Rendered
    try { Wait-GodotCheck $check } finally { $check.Process.Dispose() }
    $image = Get-Item -LiteralPath "$stage\frame00000004.png"
    if (!$image.Length) { throw 'No preview frame produced.' }
    Move-Item -LiteralPath $image.FullName -Destination "$root\build\Preview.png" -Force
    Write-Host "Captured $root\build\Preview.png"
} finally {
    Remove-Item -LiteralPath $stage -Recurse -Force
}
