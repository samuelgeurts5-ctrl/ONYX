@echo off
setlocal
cd /d "%~dp0"
title ONYX Launcher

echo.
echo  ========================================
echo             ONYX - Local AI
echo  ========================================
echo.

where python >nul 2>nul
if errorlevel 1 (
  echo Python was not found.
  echo Please install Python 3.10 or newer from:
  echo https://www.python.org/downloads/
  echo IMPORTANT: tick "Add Python to PATH" during installation.
  start "" "https://www.python.org/downloads/"
  pause
  exit /b 1
)

where ollama >nul 2>nul
if errorlevel 1 (
  echo Ollama was not found.
  echo Please install Ollama from:
  echo https://ollama.com/download
  start "" "https://ollama.com/download"
  pause
  exit /b 1
)

echo [1/4] Preparing ONYX environment...
if not exist ".venv\Scripts\python.exe" (
  python -m venv .venv
  if errorlevel 1 goto :error
)

echo [2/4] Installing required packages...
".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -r requirements.txt
if errorlevel 1 goto :error

echo [3/4] Starting local model service...
start "ONYX - Ollama" /min cmd /c "ollama serve"
set "OLLAMA_HOST=http://localhost:11434"
set "READY="
for /L %%i in (1,1,30) do (
  powershell -NoProfile -Command "try { Invoke-RestMethod -Uri 'http://localhost:11434/api/tags' -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }" >nul 2>nul
  if not errorlevel 1 set "READY=1"
  if defined READY goto :ollama_ready
  timeout /t 2 /nobreak >nul
)
echo Ollama did not start. Open the Ollama app and try again.
pause
exit /b 1

:ollama_ready
echo [4/4] Checking the AI model...
ollama list | findstr /I "qwen2.5:3b" >nul
if errorlevel 1 (
  echo Downloading Qwen 2.5 3B. This may take a while the first time...
  ollama pull qwen2.5:3b
  if errorlevel 1 goto :error
)

echo.
echo ONYX is starting. Keep this window open while using it.
".venv\Scripts\python.exe" -m streamlit run app.py
if errorlevel 1 goto :error
exit /b 0

:error
echo.
echo ONYX could not start. Check the message above.
pause
exit /b 1
