@echo off
REM Backend Testing Script
echo ========================================
echo Backend Services Testing Script
echo ========================================
echo.

echo [1/6] Checking Docker is running...
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker is not running!
    exit /b 1
)
echo ✓ Docker is running
echo.

echo [2/6] Stopping any existing containers...
docker-compose down
echo.

echo [3/6] Building backend services (this may take a while)...
docker-compose build --no-cache
if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    exit /b 1
)
echo ✓ Build completed
echo.

echo [4/6] Starting backend services...
docker-compose up -d
echo.

echo [5/6] Waiting for services to start (60 seconds)...
timeout /t 60 /nobreak
echo.

echo [6/6] Checking service health...
echo.
docker-compose ps
echo.

echo ========================================
echo Backend Services Status
echo ========================================
echo.
echo Infrastructure:
echo - MySQL:      http://localhost:3307
echo - Zookeeper:  http://localhost:2181
echo - Kafka:      http://localhost:9092
echo.
echo Services:
echo - Eureka:     http://localhost:8761
echo - API Gateway: http://localhost:8090
echo - Auth:       http://localhost:8087
echo - Product:    http://localhost:8082
echo - Order:      http://localhost:8083
echo - Cart:       http://localhost:8084
echo - Category:   http://localhost:8085
echo - Payment:    http://localhost:8088
echo - Notification: http://localhost:8089
echo.
echo ========================================
echo Next Steps:
echo ========================================
echo 1. Check Eureka Dashboard: http://localhost:8761
echo 2. View logs: docker-compose logs -f [service-name]
echo 3. Test JWT: Use test-jwt.cmd script
echo 4. Test Kafka: Use test-kafka.cmd script
echo.
pause
