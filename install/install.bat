@echo off
REM Flutter Feature Generator - Windows Installation Script
REM =========================================================

echo.
echo ========================================
echo  Flutter Feature Generator Installer
echo ========================================
echo.

REM Check if Dart is installed
where dart >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Dart SDK not found!
    echo Please install Flutter/Dart and add it to your PATH.
    echo Download from: https://flutter.dev
    exit /b 1
)

echo [1/4] Checking Dart version...
dart --version
echo.

REM Get the script directory
set "SCRIPT_DIR=%~dp0.."
echo [2/4] Tool directory: %SCRIPT_DIR%
echo.

REM Install dependencies
echo [3/4] Installing dependencies...
cd /d "%SCRIPT_DIR%"
call dart pub get
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install dependencies!
    exit /b 1
)
echo.

REM Activate globally
echo [4/4] Activating globally...
call dart pub global activate --source path "%SCRIPT_DIR%"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to activate globally!
    echo.
    echo You may need to add Dart pub cache to your PATH:
    echo   %USERPROFILE%\AppData\Local\Pub\Cache\bin
    echo.
    exit /b 1
)

echo.
echo ========================================
echo  Installation Complete!
echo ========================================
echo.
echo You can now use 'fgen' from anywhere:
echo.
echo   fgen user_profile
echo   fgen product --pagination
echo   fgen -i  (interactive mode)
echo.
echo For help: fgen --help
echo.

REM Test the installation
echo Testing installation...
call fgen --version
echo.

pause
