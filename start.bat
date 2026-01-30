@echo off
echo ================================================
echo  E-VOTING APPLICATION - QUICK START
echo ================================================
echo.
echo Checking prerequisites...
echo.

REM Check Node.js
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js is not installed!
    echo Please install Node.js from https://nodejs.org
    pause
    exit /b 1
)
echo [OK] Node.js installed

REM Check MySQL
mysql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] MySQL command not found in PATH
    echo Make sure MySQL is installed and running
)
echo [OK] MySQL check passed

REM Check Flutter
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Flutter is not installed!
    echo Please install Flutter from https://flutter.dev
    pause
    exit /b 1
)
echo [OK] Flutter installed

echo.
echo ================================================
echo  STEP 1: Backend Setup
echo ================================================
echo.

cd backend

REM Check if .env exists
if not exist .env (
    echo [INFO] Creating .env from .env.example...
    copy .env.example .env
    echo [IMPORTANT] Please edit backend/.env file and set your MySQL password!
    echo Press any key after editing .env file...
    pause
)

REM Check if node_modules exists
if not exist node_modules (
    echo [INFO] Installing backend dependencies...
    call npm install
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install backend dependencies
        pause
        exit /b 1
    )
)

echo [INFO] Starting backend server...
start "E-Voting Backend" cmd /k "npm start"
timeout /t 3 /nobreak >nul

cd ..

echo.
echo ================================================
echo  STEP 2: Frontend Setup
echo ================================================
echo.

REM Check if Flutter dependencies are installed
echo [INFO] Installing Flutter dependencies...
call flutter pub get
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install Flutter dependencies
    pause
    exit /b 1
)

echo.
echo ================================================
echo  READY TO RUN!
echo ================================================
echo.
echo Backend is running in separate window
echo.
echo Choose platform to run Flutter app:
echo   1. Android Emulator
echo   2. Chrome (Web)
echo   3. Exit
echo.
set /p choice="Enter your choice (1-3): "

if "%choice%"=="1" (
    echo [INFO] Running on Android Emulator...
    start "E-Voting Flutter" cmd /k "flutter run"
) else if "%choice%"=="2" (
    echo [INFO] Running on Chrome...
    start "E-Voting Flutter" cmd /k "flutter run -d chrome"
) else (
    echo Exiting...
)

echo.
echo ================================================
echo  SETUP COMPLETE!
echo ================================================
echo.
echo Access the application:
echo   - Backend API: http://localhost:3000
echo   - Frontend: Check the Flutter window
echo.
echo Default Login:
echo   Admin - username: admin, password: admin123
echo   User  - username: user1, password: user123
echo.
pause
