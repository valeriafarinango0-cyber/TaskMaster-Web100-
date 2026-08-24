@echo off
setlocal
cd /d "%~dp0"
flutter build web --release
if errorlevel 1 (
  echo ERROR al compilar.
  pause
  exit /b 1
)
echo.
echo Version web generada en build\web
pause
