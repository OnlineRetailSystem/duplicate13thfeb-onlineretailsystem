@echo off
echo ========================================
echo Starting Frontend Development Server
echo ========================================
echo.

echo Checking if node_modules exists...
if not exist "node_modules\" (
    echo node_modules not found. Installing dependencies...
    echo This will take 2-3 minutes...
    echo.
    npm install
    if %errorlevel% neq 0 (
        echo ERROR: npm install failed!
        pause
        exit /b 1
    )
    echo.
    echo ✓ Dependencies installed successfully
    echo.
) else (
    echo ✓ Dependencies already installed
    echo.
)

echo ========================================
echo Starting Vite Development Server...
echo ========================================
echo.
echo The frontend will open at: http://localhost:3000
echo.
echo Press Ctrl+C to stop the server
echo.

npm run dev

pause
