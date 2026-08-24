@echo off
setlocal
cd /d "%~dp0"
flutter run -d chrome --web-port 8080
pause
