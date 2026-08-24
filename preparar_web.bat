@echo off
setlocal
cd /d "%~dp0"
echo ========================================
echo   TaskMaster - Preparacion Web
echo ========================================
echo.
where flutter >nul 2>nul
if errorlevel 1 (
  echo ERROR: Flutter no esta disponible en PATH.
  echo Abre esta carpeta desde una terminal donde Flutter funcione.
  pause
  exit /b 1
)
flutter pub get
if errorlevel 1 goto :error
dart run sqflite_common_ffi_web:setup
if errorlevel 1 goto :error
echo.
echo Preparacion terminada.
echo Ejecuta: flutter run -d chrome --web-port 8080
pause
exit /b 0
:error
echo.
echo Ocurrio un error durante la preparacion.
pause
exit /b 1
