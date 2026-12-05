@echo off
setlocal
cd /d "%~dp0" || exit /b 1
if not defined PETCLINIC_SOURCE_URL if not exist .env (
    set /p "PETCLINIC_SOURCE_URL=Anonymous source repository URL: "
)
docker compose run --rm demo
set "result=%errorlevel%"
pause
exit /b %result%
