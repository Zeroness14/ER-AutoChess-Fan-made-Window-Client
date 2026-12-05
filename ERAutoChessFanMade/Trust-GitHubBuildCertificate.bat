@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Trust-GitHubBuildCertificate.ps1"
pause
