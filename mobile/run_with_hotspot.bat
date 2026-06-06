@echo off
echo ========================================
echo SkillPath - Mobile Hotspot Runner
echo ========================================
echo.

REM Find the IP address from Wi-Fi adapter
echo Finding your computer's IP address...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i /c:"Wireless LAN adapter Wi-Fi" /c:"IPv4 Address"') do (
    set "line=%%a"
    setlocal enabledelayedexpansion
    echo !line! | findstr /r "[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul
    if !errorlevel! equ 0 (
        for /f "tokens=1" %%b in ("!line!") do set "IP_ADDRESS=%%b"
        goto :found
    )
    endlocal
)

:found
if "%IP_ADDRESS%"=="" (
    echo.
    echo ERROR: Could not find IP address automatically.
    echo Please run: ipconfig
    echo Look for "Wireless LAN adapter Wi-Fi" - "IPv4 Address"
    echo.
    pause
    exit /b 1
)

echo Found IP Address: %IP_ADDRESS%
echo.

REM Check if backend is running
echo Checking if backend server is accessible...
curl -s http://%IP_ADDRESS%:5000 >nul 2>&1
if errorlevel 1 (
    echo.
    echo WARNING: Backend server might not be running!
    echo Please start the backend server first:
    echo   cd api
    echo   npm start
    echo.
    set /p CONTINUE="Continue anyway? (y/n): "
    if /i not "%CONTINUE%"=="y" exit /b 1
)

echo.
echo Starting Flutter app with API URL: http://%IP_ADDRESS%:5000
echo.
echo ========================================
echo.

REM Run Flutter with the IP address
flutter run --dart-define=API_BASE_URL=http://%IP_ADDRESS%:5000

pause

