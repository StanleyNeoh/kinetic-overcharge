@echo off
setlocal
set "editor=%~dp0..\.tools\windows\godot\4.8\Godot_v4.8-stable_win64.exe"
if not exist "%editor%" (
    echo Open v2\tooling\preview\project.godot with Godot 4.8 and press F5.
    pause
    exit /b 1
)
"%editor%" --path "%~dp0tooling\preview" --windowed --resolution 1280x720
