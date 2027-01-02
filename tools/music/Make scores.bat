@echo off
setlocal
title Make scores
cd /d "%~dp0"

rem Double-click to make scores of every song in the game.
rem Drag a Furnace song (.fur) onto this file to score that song instead.
set "WHAT=all"
if not "%~1"=="" set "WHAT=%~1"

set "PY=py -3"
%PY% --version >nul 2>nul || set "PY=python"
%PY% --version >nul 2>nul
if errorlevel 1 (
  echo This needs Python. Get it from https://www.python.org/downloads/ and try again.
  pause
  exit /b 1
)
%PY% -c "import numpy" >nul 2>nul
if errorlevel 1 (
  echo Installing NumPy, which the chord finder needs...
  %PY% -m pip install numpy
)

%PY% tcgscore.py "%WHAT%"
set "BAD=%errorlevel%"
echo.
if not "%BAD%"=="0" (
  echo Something went wrong. The message above says what.
) else (
  echo Done.
  start "" Scores
)
pause
