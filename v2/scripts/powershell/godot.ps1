# Pass all arguments through, including Godot's -- separator.
. "$PSScriptRoot\common.ps1"
& $console --path $game @args
exit $LASTEXITCODE
