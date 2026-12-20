# TriScreen Deck Presenter Pro v1.1.3 - PowerShell Windows EXE Builder
# Run: powershell -ExecutionPolicy Bypass -File .\build_exe.ps1
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$LogFile = Join-Path $PSScriptRoot "build_log.txt"
"=== TriScreen Deck Presenter Pro v1.1.3 - PowerShell Build ===" | Set-Content -LiteralPath $LogFile -Encoding utf8
"Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" | Add-Content -LiteralPath $LogFile -Encoding utf8

function Test-Py64 {
    param([string]$Cmd, [string[]]$ExtraArgs = @())
    try {
        & $Cmd @ExtraArgs -c "import sys,struct; raise SystemExit(0 if (sys.version_info[0]==3 and sys.version_info[1] in (10,11,12,13) and struct.calcsize('P')==8) else 1)" 2>$null | Out-Null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

Write-Host "[1/6] Finding 64-bit Python 3.10-3.13..." -ForegroundColor Cyan
$pyCmd = $null; $pyArgs = @()
foreach ($cand in @(
    @{cmd="py"; args=@("-3.12")},
    @{cmd="py"; args=@("-3.11")},
    @{cmd="py"; args=@("-3.13")},
    @{cmd="py"; args=@("-3.10")},
    @{cmd="py"; args=@("-3")},
    @{cmd="python"; args=@()}
)) {
    if (Test-Py64 -Cmd $cand.cmd -ExtraArgs $cand.args) {
        $pyCmd = $cand.cmd; $pyArgs = $cand.args; break
    }
}
if (-not $pyCmd) {
    throw "64-bit Python 3.10-3.13 not found. Install Python 3.12 (64-bit) from https://www.python.org/downloads/ and check 'Add Python to PATH'."
}
Write-Host "Using: $pyCmd $($pyArgs -join ' ')"

$venvPy = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
Write-Host "[2/6] Preparing .venv..." -ForegroundColor Cyan
if ((Test-Path -LiteralPath $venvPy) -and (-not (Test-Py64 -Cmd $venvPy))) {
    Write-Host "Existing .venv is incompatible. Rebuilding..." -ForegroundColor Yellow
    Remove-Item -LiteralPath (Join-Path $PSScriptRoot ".venv") -Recurse -Force
}
if (-not (Test-Path -LiteralPath $venvPy)) {
    & $pyCmd @pyArgs -m venv ".venv" 2>&1 | Tee-Object -FilePath $LogFile -Append | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to create .venv. Check build_log.txt" }
}

Write-Host "[3/6] Installing dependencies..." -ForegroundColor Cyan
& $venvPy -m pip install --upgrade pip 2>&1 | Add-Content -LiteralPath $LogFile
& $venvPy -m pip install --upgrade -r requirements.txt 2>&1 | Add-Content -LiteralPath $LogFile
if ($LASTEXITCODE -ne 0) { throw "pip install failed. Check build_log.txt" }

Write-Host "[4/6] Checking syntax and icon..." -ForegroundColor Cyan
& $venvPy -m py_compile triscreen_presenter.py 2>&1 | Add-Content -LiteralPath $LogFile
if ($LASTEXITCODE -ne 0) { throw "Syntax check failed. Check build_log.txt" }
if (-not (Test-Path -LiteralPath "app_icon.ico")) {
    & $venvPy generate_icon.py 2>&1 | Add-Content -LiteralPath $LogFile
}

$common = @(
    "-m", "PyInstaller", "--noconfirm", "--clean", "--noupx",
    "--windowed", "--icon", "app_icon.ico",
    "--add-data", "app_icon.ico;.", "--add-data", "app_icon.png;.",
    "--collect-data", "pptx",
    "--hidden-import", "win32com", "--hidden-import", "win32com.client",
    "--hidden-import", "win32api", "--hidden-import", "win32con",
    "--hidden-import", "pythoncom", "--hidden-import", "pywintypes",
    "--hidden-import", "pymupdf", "--hidden-import", "pptx",
    "--hidden-import", "lxml.etree", "--hidden-import", "lxml._elementpath"
)

Write-Host "[5/6] Building OneFile EXE..." -ForegroundColor Cyan
& $venvPy @common --name TriScreen_Presenter --onefile triscreen_presenter.py 2>&1 | Add-Content -LiteralPath $LogFile
if ($LASTEXITCODE -ne 0 -or -not (Test-Path "dist\TriScreen_Presenter.exe")) {
    throw "OneFile build failed. Check build_log.txt"
}

Write-Host "[6/6] Building OneDir Bundle..." -ForegroundColor Cyan
& $venvPy @common --name TriScreen_Presenter_Dir --onedir triscreen_presenter.py 2>&1 | Add-Content -LiteralPath $LogFile
if ($LASTEXITCODE -ne 0 -or -not (Test-Path "dist\TriScreen_Presenter_Dir\TriScreen_Presenter_Dir.exe")) {
    throw "OneDir build failed. Check build_log.txt"
}

Write-Host "`n[SUCCESS] Build completed!" -ForegroundColor Green
Get-Item "dist\TriScreen_Presenter.exe", "dist\TriScreen_Presenter_Dir\TriScreen_Presenter_Dir.exe" |
    Select-Object FullName, @{Name="SizeMB";Expression={[math]::Round($_.Length/1MB,2)}}
Start-Process explorer.exe (Join-Path $PSScriptRoot "dist")
