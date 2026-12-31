@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-website.ps1" -OpenBrowser
echo.
echo Website server stopped. Press any key to close this window.
pause >nul
