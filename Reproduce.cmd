@echo off
setlocal
cd /d "%~dp0" || exit /b 1
if not exist "package\compose.yaml" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Get-Package.ps1"
    if errorlevel 1 (
        pause
        exit /b 1
    )
)
docker compose run --rm demo
set "result=%errorlevel%"
pause
exit /b %result%
