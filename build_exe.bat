@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

set "LOG=%~dp0build_log.txt"
echo === TriScreen Deck Presenter Pro v1.1.3 - Windows EXE Build === > "%LOG%"
echo Started: %DATE% %TIME% >> "%LOG%"
echo Folder: %~dp0 >> "%LOG%"
echo.

echo [1/6] Detecting 64-bit Python 3.10 - 3.13 ...
set "PY_CMD="
set "CHECK_CODE=import sys,struct; raise SystemExit(0 if (sys.version_info[0]==3 and sys.version_info[1] in (10,11,12,13) and struct.calcsize('P')==8) else 1)"

py -3.12 -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_py312

py -3.11 -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_py311

py -3.13 -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_py313

py -3.10 -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_py310

py -3 -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_py3

python -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :use_python

echo [ERROR] 64-bit Python 3.10-3.13 not found!
echo Please install Python 3.12 64-bit from https://www.python.org/downloads/
echo Remember to check "Add Python to PATH" during installation.
echo [ERROR] 64-bit Python 3.10-3.13 not found. >> "%LOG%"
goto :fail

:use_py312
set "PY_CMD=py -3.12"
goto :py_found
:use_py311
set "PY_CMD=py -3.11"
goto :py_found
:use_py313
set "PY_CMD=py -3.13"
goto :py_found
:use_py310
set "PY_CMD=py -3.10"
goto :py_found
:use_py3
set "PY_CMD=py -3"
goto :py_found
:use_python
set "PY_CMD=python"
goto :py_found

:py_found
echo Using: %PY_CMD%
%PY_CMD% --version >> "%LOG%" 2>&1

echo [2/6] Checking virtual environment .venv ...
if not exist ".venv\Scripts\python.exe" goto :create_venv
".venv\Scripts\python.exe" -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :venv_ready
echo Existing .venv is incompatible or damaged. Rebuilding .venv ...
echo Rebuilding .venv ... >> "%LOG%"
rmdir /s /q ".venv" >> "%LOG%" 2>&1

:create_venv
%PY_CMD% -m venv .venv >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

:venv_ready
set "VENV_PY=%~dp0.venv\Scripts\python.exe"
if not exist "%VENV_PY%" goto :fail

echo [3/6] Installing dependencies (may take 1-2 minutes)...
"%VENV_PY%" -m pip install --upgrade pip >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

"%VENV_PY%" -m pip install --upgrade -r requirements.txt >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

echo [4/6] Verifying source syntax and icons ...
if not exist "triscreen_presenter.py" goto :missing_main
"%VENV_PY%" -m py_compile triscreen_presenter.py >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

if exist "app_icon.ico" goto :icon_ok
"%VENV_PY%" generate_icon.py >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

:icon_ok
echo [5/6] Building OneFile EXE dist\TriScreen_Presenter.exe ...
"%VENV_PY%" -m PyInstaller --noconfirm --clean --noupx ^
  --name TriScreen_Presenter ^
  --windowed ^
  --onefile ^
  --icon app_icon.ico ^
  --add-data "app_icon.ico;." ^
  --add-data "app_icon.png;." ^
  --collect-data pptx ^
  --hidden-import win32com ^
  --hidden-import win32com.client ^
  --hidden-import win32api ^
  --hidden-import win32con ^
  --hidden-import pythoncom ^
  --hidden-import pywintypes ^
  --hidden-import pymupdf ^
  --hidden-import pptx ^
  --hidden-import lxml.etree ^
  --hidden-import lxml._elementpath ^
  triscreen_presenter.py >> "%LOG%" 2>&1
if errorlevel 1 goto :fail
if not exist "dist\TriScreen_Presenter.exe" goto :fail

echo [6/6] Building OneDir Bundle for fast live-event startup ...
"%VENV_PY%" -m PyInstaller --noconfirm --clean --noupx ^
  --name TriScreen_Presenter_Dir ^
  --windowed ^
  --onedir ^
  --icon app_icon.ico ^
  --add-data "app_icon.ico;." ^
  --add-data "app_icon.png;." ^
  --collect-data pptx ^
  --hidden-import win32com ^
  --hidden-import win32com.client ^
  --hidden-import win32api ^
  --hidden-import win32con ^
  --hidden-import pythoncom ^
  --hidden-import pywintypes ^
  --hidden-import pymupdf ^
  --hidden-import pptx ^
  --hidden-import lxml.etree ^
  --hidden-import lxml._elementpath ^
  triscreen_presenter.py >> "%LOG%" 2>&1
if errorlevel 1 goto :fail
if not exist "dist\TriScreen_Presenter_Dir\TriScreen_Presenter_Dir.exe" goto :fail

echo.
echo [SUCCESS] Build completed!
echo   - Single EXE       : dist\TriScreen_Presenter.exe
echo   - Fast-start folder: dist\TriScreen_Presenter_Dir\TriScreen_Presenter_Dir.exe
echo   - Build log        : build_log.txt
echo Finished: %DATE% %TIME% >> "%LOG%"
echo.
start "" explorer.exe "%~dp0dist"
pause
exit /b 0

:missing_main
echo [ERROR] Missing triscreen_presenter.py in current folder. >> "%LOG%"
goto :fail

:fail
echo.
echo [ERROR] Build failed. Last 30 lines of build_log.txt:
echo ---------------------------------------------------------------
powershell -NoProfile -Command "if (Test-Path -LiteralPath $env:LOG) { Get-Content -LiteralPath $env:LOG -Tail 30 }"
echo ---------------------------------------------------------------
echo Full log saved at: %LOG%
pause
exit /b 1
