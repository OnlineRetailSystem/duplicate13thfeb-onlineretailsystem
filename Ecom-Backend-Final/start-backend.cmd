@echo off
echo ========================================
echo Starting Backend Services
echo ========================================
echo.

echo Step 1: Stopping any existing containers...
docker-compose down
echo.

echo Step 2: Building services (this will take several minutes)...
docker-compose build
if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)
echo.

echo Step 3: Starting all services...
docker-compose up -d
echo.

echo Step 4: Waiting for services to initialize (60 seconds)...
timeout /t 60 /nobreak
echo.

echo Step 5: Checking service status...
docker-compose ps
echo.

echo ========================================
echo Backend Services Started
echo ========================================
echo.
echo Check Eureka Dashboard: http://localhost:8761
echo API Gateway: http://localhost:8090
echo.
echo To view logs: docker-compose logs -f
echo To stop: docker-compose down
echo.
pause
