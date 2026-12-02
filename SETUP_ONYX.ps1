$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

function Write-Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [Environment]::GetEnvironmentVariable("Path", "User")
}

function Find-Python {
    Refresh-Path
    $known = Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"
    if (Test-Path $known) {
        try {
            & $known -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" *> $null
            if ($LASTEXITCODE -eq 0) { return $known }
        } catch {}
    }
    $cmd = Get-Command python.exe -ErrorAction SilentlyContinue
    if ($cmd) {
        try {
            & $cmd.Source -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" *> $null
            if ($LASTEXITCODE -eq 0) { return $cmd.Source }
        } catch {}
    }
    return $null
}

try {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Magenta
    Write-Host "          ONYX - Automatic Setup" -ForegroundColor Magenta
    Write-Host "========================================" -ForegroundColor Magenta

    if (-not [Environment]::Is64BitOperatingSystem) {
        throw "ONYX setup currently supports 64-bit Windows only."
    }

    Write-Step "Checking Python"
    $Python = Find-Python
    if (-not $Python) {
        $Winget = Get-Command winget.exe -ErrorAction SilentlyContinue
        if ($Winget) {
            Write-Host "Installing Python 3.12 for your Windows account..."
            & $Winget.Source install --id Python.Python.3.12 --exact --scope user --silent --accept-package-agreements --accept-source-agreements
            Refresh-Path
            $Python = Find-Python
        }
    }

    if (-not $Python) {
        Write-Host "Downloading the official Python installer..."
        $Installer = Join-Path $env:TEMP "onyx-python-3.12.10.exe"
        Invoke-WebRequest -Uri "https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe" -OutFile $Installer
        $Proc = Start-Process -FilePath $Installer -ArgumentList "/quiet InstallAllUsers=0 PrependPath=0 Include_pip=1 Include_launcher=0" -Wait -PassThru
        if ($Proc.ExitCode -ne 0) { throw "Python setup failed (exit code $($Proc.ExitCode))." }
        $Python = Find-Python
        if (-not $Python) {
            $Python = Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"
        }
        if (-not (Test-Path $Python)) { throw "Python installed but could not be located. Restart Windows and try again." }
        Remove-Item $Installer -Force -ErrorAction SilentlyContinue
    }

    Write-Host "Python is ready."

    Write-Step "Checking Ollama"
    Refresh-Path
    $OllamaCommand = Get-Command ollama.exe -ErrorAction SilentlyContinue
    if (-not $OllamaCommand) {
        Write-Host "Installing Ollama using its official Windows installer..."
        Invoke-Expression (Invoke-RestMethod -Uri "https://ollama.com/install.ps1")
        Refresh-Path
        $OllamaCommand = Get-Command ollama.exe -ErrorAction SilentlyContinue
    }
    $Ollama = $null
    if ($OllamaCommand) { $Ollama = $OllamaCommand.Source }
    if (-not $Ollama) {
        $Candidate = Join-Path $env:LOCALAPPDATA "Programs\Ollama\ollama.exe"
        if (Test-Path $Candidate) { $Ollama = $Candidate }
    }
    if (-not $Ollama) { throw "Ollama could not be found after installation. Please restart Windows and run START_ONYX.bat again." }
    Write-Host "Ollama is ready."

    Write-Step "Preparing ONYX and installing its Python packages"
    $VenvPython = Join-Path $Root ".venv\Scripts\python.exe"
    if (-not (Test-Path $VenvPython)) {
        & $Python -m venv (Join-Path $Root ".venv")
        if ($LASTEXITCODE -ne 0) { throw "Could not create ONYX's private Python environment." }
    }
    & $VenvPython -m pip install --disable-pip-version-check --upgrade pip
    if ($LASTEXITCODE -ne 0) { throw "Could not prepare pip." }
    & $VenvPython -m pip install --disable-pip-version-check -r (Join-Path $Root "requirements.txt")
    if ($LASTEXITCODE -ne 0) { throw "Could not install ONYX's Python packages." }

    Write-Step "Starting the local AI engine"
    $Ready = $false
    try {
        Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 2 | Out-Null
        $Ready = $true
    } catch {}
    if (-not $Ready) {
        Start-Process -FilePath $Ollama -ArgumentList "serve" -WindowStyle Hidden
        for ($i = 0; $i -lt 60; $i++) {
            Start-Sleep -Seconds 2
            try {
                Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 2 | Out-Null
                $Ready = $true
                break
            } catch {}
        }
    }
    if (-not $Ready) { throw "Ollama did not start. Restart your computer and try again." }

    Write-Step "Downloading ONYX's AI model (first launch only)"
    & $Ollama list | Out-Null
    & $Ollama pull qwen2.5:3b
    if ($LASTEXITCODE -ne 0) { throw "The AI model download failed. Check your internet connection and run START_ONYX.bat again." }

    Write-Step "Launching ONYX"
    Write-Host "Your browser will open. Keep this window open while using ONYX."
    & $VenvPython -m streamlit run (Join-Path $Root "app.py")
    if ($LASTEXITCODE -ne 0) { throw "ONYX closed with an error." }
}
catch {
    Write-Host ""
    Write-Host "SETUP ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to close"
    exit 1
}
