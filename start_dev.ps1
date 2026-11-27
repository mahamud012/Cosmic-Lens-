$ErrorActionPreference = "Stop"

Write-Host "Starting Cosmic Lens (NASA SPHEREx Explorer v5.1)..." -ForegroundColor Cyan

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

$VenvPython = Join-Path $RootDir "backend\.venv\Scripts\python.exe"
if (-Not (Test-Path $VenvPython)) {
    $VenvPython = "python"
}

Write-Host "1. Launching FastAPI Backend on http://127.0.0.1:8000 ..." -ForegroundColor Green
Start-Process -NoNewWindow -FilePath $VenvPython -ArgumentList "-m", "uvicorn", "backend.main:app", "--host", "127.0.0.1", "--port", "8000"

Write-Host "2. Launching Next.js Frontend on http://localhost:3000 ..." -ForegroundColor Green
Set-Location (Join-Path $RootDir "frontend")
npm.cmd run dev
