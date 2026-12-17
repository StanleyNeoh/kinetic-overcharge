# Loaded by build.ps1 -Release. Use the same project snapshot as the export.
function Get-ReleaseVersion {
    $settings = Get-Content -LiteralPath "$game\project.godot" -Raw -Encoding UTF8
    if ($settings -notmatch '(?m)^config/version="([0-9]+\.[0-9]+\.[0-9]+)"\r?$') {
        throw 'Set config/version in game/project.godot to a version such as "1.0.0".'
    }
    return $Matches[1]
}

function New-ReleaseArchive {
    param([string]$Folder, [string[]]$Files, [string]$Version)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $destination = Join-Path $root 'build\releases'
    [void][IO.Directory]::CreateDirectory($destination)
    $name = "KineticOvercharge-v$Version-$Folder-x86_64.zip"
    $stage = Join-Path $destination ('.package-' + [guid]::NewGuid().ToString('N'))
    $payload = Join-Path $stage 'payload'
    $archive = Join-Path $stage $name
    [void][IO.Directory]::CreateDirectory($payload)
    try {
        Copy-Item -LiteralPath $Files -Destination $payload
        Copy-Item "$game\addons\webrtc_native\LICENSE.*" -Destination $payload
        Invoke-GodotCheck "licenses-$Folder" @('--script',"$root\scripts\shared\licenses.gd",'--',"$payload\Godot-Licenses.txt")
        $play = [IO.File]::ReadAllText("$root\PLAY.md").Replace('.scratch/private-playtest/trial.md','trial.md')
        $trial = [IO.File]::ReadAllText("$root\.scratch\private-playtest\trial.md") -replace '\[(\d+)\]\(issues/[^)]+\)','ticket $1'
        [IO.File]::WriteAllText("$payload\PLAY.md", $play)
        [IO.File]::WriteAllText("$payload\trial.md", $trial.Replace('../../SETUP.md#host-on-a-linux-vps','PLAY.md#two-pilots'))
        $revision = 'unknown'
        if (Get-Command git -ErrorAction SilentlyContinue) {
            $description = git -C $root describe --always --dirty
            if ($LASTEXITCODE -eq 0) { $revision = $description }
        }
        $engine = [IO.File]::ReadAllText("$logs\version.log").Trim()
        $lines = @("Kinetic Overcharge v$Version", "$Folder x86-64", "Godot $engine", "Revision $revision")
        [IO.File]::WriteAllText("$payload\BUILD.txt", ($lines -join "`n") + "`n")

        [IO.Compression.ZipFile]::CreateFromDirectory($payload, $archive)
        $check = Join-Path $stage 'check'
        [IO.Compression.ZipFile]::ExtractToDirectory($archive, $check)
        foreach ($file in Get-ChildItem -LiteralPath $payload -File) {
            $copy = Join-Path $check $file.Name
            if (!$file.Length -or (Get-FileHash -LiteralPath $copy).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
                throw "ZIP verification failed for $($file.Name)"
            }
        }
        $hash = (Get-FileHash -LiteralPath $archive).Hash.ToLowerInvariant()
        [IO.File]::WriteAllText("$archive.sha256", "$hash  $name`n")
        Move-Item -LiteralPath $archive,"$archive.sha256" -Destination $destination -Force
        Write-Host "Verified $destination\$name and wrote SHA-256 checksum"
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
