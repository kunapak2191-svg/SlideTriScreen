@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

set "LOG=%~dp0install_log.txt"
echo === TriScreen Deck Presenter Pro v1.1.3 - Setup Log === > "%LOG%"
echo Started: %DATE% %TIME% >> "%LOG%"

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

echo [ERROR] 64-bit Python 3.10-3.13 not found. Check install_log.txt
echo [ERROR] Install Python 3.12 64-bit from python.org and check Add Python to PATH. >> "%LOG%"
pause
exit /b 1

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
if not exist ".venv\Scripts\python.exe" goto :create_venv
".venv\Scripts\python.exe" -c "%CHECK_CODE%" >nul 2>&1
if not errorlevel 1 goto :deps
echo Rebuilding incompatible .venv ...
rmdir /s /q ".venv" >> "%LOG%" 2>&1

:create_venv
echo [1/2] Creating virtual environment...
%PY_CMD% -m venv .venv >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

:deps
echo [2/2] Checking dependencies...
".venv\Scripts\python.exe" -m pip install --upgrade pip >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

".venv\Scripts\python.exe" -m pip install -r requirements.txt >> "%LOG%" 2>&1
if errorlevel 1 goto :fail

start "" ".venv\Scripts\pythonw.exe" triscreen_presenter.py
exit /b 0

:fail
echo.
echo [ERROR] Setup failed. Check install_log.txt
powershell -NoProfile -Command "if (Test-Path -LiteralPath $env:LOG) { Get-Content -LiteralPath $env:LOG -Tail 25 }"
pause
exit /b 1
