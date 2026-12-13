@echo off
rem Double-click to send all changes in this folder to GitHub.
cd /d "%~dp0"
set "GIT=git"
where git >nul 2>nul || set "GIT=C:\Program Files\Git\cmd\git.exe"
if not exist ".git" (
  echo First run in this folder: linking it to GitHub...
  "%GIT%" init -q
  "%GIT%" remote add origin https://github.com/nguyenbaochau21920/study-tracker.git
  "%GIT%" fetch -q origin main
  "%GIT%" reset -q --soft origin/main
  "%GIT%" branch -M main
)
"%GIT%" add -A
"%GIT%" commit -m "Update %date% %time:~0,5%"
"%GIT%" push -u origin main
echo.
if errorlevel 1 (echo PUSH FAILED - see the message above.) else (echo DONE - the website updates in about 1 minute.)
timeout /t 15
