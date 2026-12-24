@echo off
setlocal
set "tools=%~dp0..\.tools\windows\godot\4.8"
set "editor=%tools%\Godot_v4.8-stable_win64.exe"
if not exist "%editor%" (
    echo Open v2\game\project.godot in Godot 4.8 and press F5.
    pause
    exit /b 1
)
if not exist "%~dp0game\.godot\uid_cache.bin" (
    "%tools%\Godot_v4.8-stable_win64_console.exe" --headless --path "%~dp0game" --import
    if errorlevel 1 (
        pause
        exit /b 1
    )
)
start "" "%editor%" --path "%~dp0game"
