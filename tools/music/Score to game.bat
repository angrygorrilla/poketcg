@echo off
setlocal
title Score to game
cd /d "%~dp0"

if "%~1"=="" (
  echo Drag a MuseScore or MusicXML score onto this file to turn it into a song for the game.
  pause
  exit /b
)
set "PY=py -3"
%PY% --version >nul 2>nul || set "PY=python"
%PY% --version >nul 2>nul
if errorlevel 1 (
  echo This needs Python. Get it from https://www.python.org/downloads/ and try again.
  pause
  exit /b 1
)

%PY% score2game.py "%~1"
set "BAD=%errorlevel%"
echo.
if not "%BAD%"=="0" (
  echo Something went wrong. The message above says what.
) else (
  echo Done.
  start "" Songs
)
pause
