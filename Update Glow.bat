@echo off
title Update Glow
echo Getting the latest Glow from GitHub...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update.ps1" -Verbose
echo.
pause
