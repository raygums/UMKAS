@echo off
echo ========================================
echo   MyApp - Setup Script
echo ========================================
echo.

REM Check Node.js
echo [1/6] Checking Node.js...
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js tidak terinstall!
    echo Download di: https://nodejs.org/
    pause
    exit /b 1
)
echo OK - Node.js terinstall
echo.

REM Check PostgreSQL
echo [2/6] Checking PostgreSQL...
psql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo WARNING: PostgreSQL mungkin belum terinstall atau belum ada di PATH
    echo Pastikan PostgreSQL sudah terinstall
)
echo.

REM Install Backend Dependencies
echo [3/6] Installing backend dependencies...
cd backend
if not exist node_modules (
    call npm install
    if %errorlevel% neq 0 (
        echo ERROR: Gagal install backend dependencies
        pause
        exit /b 1
    )
)
echo OK - Backend dependencies terinstall
echo.

REM Setup .env
echo [4/6] Setting up .env file...
if not exist .env (
    copy .env.example .env
    echo WARNING: File .env dibuat dari .env.example
    echo PENTING: Edit file backend\.env dan sesuaikan dengan konfigurasi database Anda!
    echo.
    pause
)
echo.

REM Initialize Database
echo [5/6] Initializing database...
echo PASTIKAN database PostgreSQL sudah dibuat dengan nama yang sesuai di .env
echo Tekan ENTER untuk lanjut atau Ctrl+C untuk batal...
pause
call npm run init-db
if %errorlevel% neq 0 (
    echo ERROR: Gagal inisialisasi database
    echo Periksa konfigurasi database di .env
    pause
    exit /b 1
)
echo OK - Database initialized
echo.

REM Setup Flutter
echo [6/6] Setting up Flutter app...
cd ..\myapp
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Flutter tidak terinstall!
    echo Download di: https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
)

call flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: Gagal install Flutter dependencies
    pause
    exit /b 1
)
echo OK - Flutter dependencies terinstall
echo.

echo ========================================
echo   Setup Selesai!
echo ========================================
echo.
echo Langkah selanjutnya:
echo 1. Edit file backend\.env (jika belum)
echo 2. Jalankan backend:
echo    cd backend
echo    npm start
echo.
echo 3. Jalankan Flutter app (di terminal baru):
echo    cd myapp
echo    flutter run
echo.
echo 4. Untuk device fisik/HP, edit:
echo    myapp\lib\services\api_service.dart
echo    Ganti baseUrl dengan IP komputer Anda
echo.
pause
