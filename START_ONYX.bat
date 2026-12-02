@echo off
setlocal
cd /d "%~dp0"
title ONYX - Automatic Setup

echo.
echo  ========================================
echo       ONYX - Automatic Setup and Start
echo  ========================================
echo.
echo ONYX will check for and install its required software,
echo prepare its environment, download the AI model, and start.
echo An internet connection is required for first-time setup.
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SETUP_ONYX.ps1"
if errorlevel 1 (
  echo.
  echo ONYX setup did not finish. Read the error above.
  pause
)
