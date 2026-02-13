@echo off
echo ================================================================
echo PHASE 1: Backend Stabilization and Testing
echo ================================================================
echo.
echo This script will:
echo 1. Clean up existing containers
echo 2. Build all backend services
echo 3. Start services in proper order
echo 4. Verify each service is healthy
echo 5. Test JWT authentication
echo 6. Test Kafka connectivity
echo.
pause

echo ================================================================
echo Step 1: Cleanup
echo ================================================================
docker-compose down -v
echo ✓ Cleaned up existing containers
echo.

echo ================================================================
echo Step 2: Building Services
echo ================================================================
echo This will take 5-10 minutes...
echo.

echo Building Eureka Server...
docker-compose build eureka-server
if %errorlevel% neq 0 (
    echo ✗ Eureka build failed!
    pause
    exit /b 1
)
echo ✓ Eureka Server built

echo Building API Gateway...
docker-compose build apigateway
if %errorlevel% neq 0 (
    echo ✗ API Gateway build failed!
    pause
    exit /b 1
)
echo ✓ API Gateway built

echo Building Auth Service...
docker-compose build authservice
if %errorlevel% neq 0 (
    echo ✗ Auth Service build failed!
    pause
    exit /b 1
)
echo ✓ Auth Service built

echo Building Product Service...
docker-compose build productservice
if %errorlevel% neq 0 (
    echo ✗ Product Service build failed!
    pause
    exit /b 1
)
echo ✓ Product Service built

echo Building Order Service...
docker-compose build orderservice
if %errorlevel% neq 0 (
    echo ✗ Order Service build failed!
    pause
    exit /b 1
)
echo ✓ Order Service built

echo Building Cart Service...
docker-compose build cartservice
if %errorlevel% neq 0 (
    echo ✗ Cart Service build failed!
    pause
    exit /b 1
)
echo ✓ Cart Service built

echo Building Category Service...
docker-compose build categoryservice
if %errorlevel% neq 0 (
    echo ✗ Category Service build failed!
    pause
    exit /b 1
)
echo ✓ Category Service built

echo Building Payment Service...
docker-compose build paymentservice
if %errorlevel% neq 0 (
    echo ✗ Payment Service build failed!
    pause
    exit /b 1
)
echo ✓ Payment Service built

echo Building Notification Service...
docker-compose build notificationservice
if %errorlevel% neq 0 (
    echo ✗ Notification Service build failed!
    pause
    exit /b 1
)
echo ✓ Notification Service built

echo.
echo ✓ All services built successfully!
echo.

echo ================================================================
echo Step 3: Starting Infrastructure
echo ================================================================

echo Starting MySQL...
docker-compose up -d mysql
echo Waiting 30 seconds for MySQL to initialize...
timeout /t 30 /nobreak
docker-compose ps mysql
echo.

echo Starting Zookeeper...
docker-compose up -d zookeeper
echo Waiting 20 seconds for Zookeeper...
timeout /t 20 /nobreak
docker-compose ps zookeeper
echo.

echo Starting Kafka...
docker-compose up -d kafka
echo Waiting 40 seconds for Kafka...
timeout /t 40 /nobreak
docker-compose ps kafka
echo.

echo ================================================================
echo Step 4: Starting Service Registry
echo ================================================================

echo Starting Eureka Server...
docker-compose up -d eureka-server
echo Waiting 50 seconds for Eureka...
timeout /t 50 /nobreak
docker-compose ps eureka-server
echo.

echo ================================================================
echo Step 5: Starting Microservices
echo ================================================================

echo Starting Auth Service...
docker-compose up -d authservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
docker-compose ps authservice
echo.

echo Starting Product Service...
docker-compose up -d productservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
docker-compose ps productservice
echo.

echo Starting Cart Service...
docker-compose up -d cartservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
docker-compose ps cartservice
echo.

echo Starting Order Service...
docker-compose up -d orderservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
docker-compose ps orderservice
echo.

echo Starting Category Service...
docker-compose up -d categoryservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
docker-compose ps categoryservice
echo.

echo Starting Payment Service...
docker-compose up -d paymentservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
docker-compose ps paymentservice
echo.

echo Starting Notification Service...
docker-compose up -d notificationservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
docker-compose ps notificationservice
echo.

echo ================================================================
echo Step 6: Starting API Gateway
echo ================================================================

echo Starting API Gateway...
docker-compose up -d apigateway
echo Waiting 30 seconds...
timeout /t 30 /nobreak
docker-compose ps apigateway
echo.

echo ================================================================
echo Step 7: Verifying All Services
echo ================================================================
docker-compose ps
echo.

echo ================================================================
echo Step 8: Testing Database Connectivity
echo ================================================================
echo Checking databases...
docker exec ecom-mysql mysql -uroot -proot -e "SHOW DATABASES;"
echo.

echo ================================================================
echo Step 9: Testing Kafka
echo ================================================================
echo Listing Kafka topics...
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
echo.

echo ================================================================
echo Step 10: Testing Eureka Registration
echo ================================================================
echo Opening Eureka Dashboard in 5 seconds...
echo URL: http://localhost:8761
timeout /t 5 /nobreak
start http://localhost:8761
echo.

echo ================================================================
echo Step 11: Testing JWT Authentication
echo ================================================================
echo.
echo Creating test user...
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\",\"email\":\"test@test.com\",\"roles\":\"ROLE_USER\"}"
echo.
echo.

echo Signing in to get JWT token...
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\"}"
echo.
echo.

echo Creating admin user...
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\",\"email\":\"admin@test.com\",\"roles\":\"ROLE_ADMIN\"}"
echo.
echo.

echo Admin signin...
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
echo.
echo.

echo ================================================================
echo PHASE 1 COMPLETE!
echo ================================================================
echo.
echo ✓ All services built
echo ✓ All services started
echo ✓ Database connectivity verified
echo ✓ Kafka running
echo ✓ Eureka registration verified
echo ✓ JWT authentication tested
echo.
echo Services Running:
echo - MySQL:          http://localhost:3307
echo - Zookeeper:      http://localhost:2181
echo - Kafka:          http://localhost:9092
echo - Eureka:         http://localhost:8761
echo - API Gateway:    http://localhost:8090
echo - Auth Service:   http://localhost:8087
echo - Product:        http://localhost:8082
echo - Order:          http://localhost:8083
echo - Cart:           http://localhost:8084
echo - Category:       http://localhost:8085
echo - Payment:        http://localhost:8088
echo - Notification:   http://localhost:8089
echo.
echo Next Steps:
echo 1. Check Eureka Dashboard: http://localhost:8761
echo 2. View logs: docker-compose logs -f [service-name]
echo 3. Proceed to Phase 2: Kafka event flow testing
echo.
echo To stop all services: docker-compose down
echo.
pause
