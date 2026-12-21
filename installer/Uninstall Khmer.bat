@echo off
title GTA VI Khmer - Uninstall
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0files\installer.ps1" -Mode uninstall
echo.
pause
