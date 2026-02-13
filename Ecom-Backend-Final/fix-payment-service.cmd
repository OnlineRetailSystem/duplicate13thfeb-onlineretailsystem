@echo off
echo ========================================
echo Fixing Payment Service Eureka Registration
echo ========================================
echo.

echo Changes made:
echo 1. Added Eureka Client dependency to pom.xml
echo 2. Added Eureka configuration to application.properties
echo 3. Added @EnableDiscoveryClient annotation
echo 4. Updated docker-compose.yml with Eureka dependency
echo.

echo Stopping Payment Service...
docker-compose stop paymentservice
docker-compose rm -f paymentservice
echo.

echo Rebuilding Payment Service...
docker-compose build paymentservice
if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)
echo ✓ Payment Service rebuilt successfully
echo.

echo Starting Payment Service...
docker-compose up -d paymentservice
echo.

echo Waiting 30 seconds for service to start...
timeout /t 30 /nobreak
echo.

echo Checking Payment Service status...
docker-compose ps paymentservice
echo.

echo Checking Payment Service logs...
docker-compose logs --tail=50 paymentservice
echo.

echo ========================================
echo Verification
echo ========================================
echo.
echo 1. Check Eureka Dashboard: http://localhost:8761
echo    - PAYMENTSERVICE should now appear in the list
echo.
echo 2. Check Payment Service health:
echo    curl http://localhost:8088/actuator/health
echo.
echo 3. View logs:
echo    docker-compose logs -f paymentservice
echo.

pause
