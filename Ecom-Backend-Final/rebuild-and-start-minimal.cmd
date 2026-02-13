@echo off
echo ========================================
echo Rebuild and Start Minimal Backend
echo ========================================
echo.
echo This will:
echo 1. Build only ESSENTIAL service images
echo 2. Start them in stages to avoid CPU overload
echo.
echo Services to build:
echo - Eureka Server
echo - API Gateway (with JWT)
echo - Auth Service (with JWT)
echo - Product Service
echo - Cart Service
echo.
echo Estimated time: 5-7 minutes
echo.
pause

echo ========================================
echo Step 1: Clean up any existing containers
echo ========================================
docker-compose -f docker-compose-optimized.yml down -v
echo.

echo ========================================
echo Step 2: Building Eureka Server...
echo ========================================
docker-compose -f docker-compose-optimized.yml build eureka-server
if %errorlevel% neq 0 (
    echo ERROR: Eureka build failed!
    pause
    exit /b 1
)
echo ✓ Eureka Server built successfully
echo.

echo ========================================
echo Step 3: Building API Gateway...
echo ========================================
docker-compose -f docker-compose-optimized.yml build apigateway
if %errorlevel% neq 0 (
    echo ERROR: API Gateway build failed!
    pause
    exit /b 1
)
echo ✓ API Gateway built successfully
echo.

echo ========================================
echo Step 4: Building Auth Service...
echo ========================================
docker-compose -f docker-compose-optimized.yml build authservice
if %errorlevel% neq 0 (
    echo ERROR: Auth Service build failed!
    pause
    exit /b 1
)
echo ✓ Auth Service built successfully
echo.

echo ========================================
echo Step 5: Building Product Service...
echo ========================================
docker-compose -f docker-compose-optimized.yml build productservice
if %errorlevel% neq 0 (
    echo ERROR: Product Service build failed!
    pause
    exit /b 1
)
echo ✓ Product Service built successfully
echo.

echo ========================================
echo Step 6: Building Cart Service...
echo ========================================
docker-compose -f docker-compose-optimized.yml build cartservice
if %errorlevel% neq 0 (
    echo ERROR: Cart Service build failed!
    pause
    exit /b 1
)
echo ✓ Cart Service built successfully
echo.

echo ========================================
echo All images built successfully!
echo ========================================
echo.
echo Now starting services in stages...
echo.

echo ========================================
echo Stage 1: Starting MySQL...
echo ========================================
docker-compose -f docker-compose-optimized.yml up -d mysql
echo Waiting 30 seconds for MySQL to initialize...
timeout /t 30 /nobreak
echo.

echo ========================================
echo Stage 2: Starting Eureka Server...
echo ========================================
docker-compose -f docker-compose-optimized.yml up -d eureka-server
echo Waiting 40 seconds for Eureka to start...
timeout /t 40 /nobreak
echo.

echo ========================================
echo Stage 3: Starting Auth Service...
echo ========================================
docker-compose -f docker-compose-optimized.yml up -d authservice
echo Waiting 30 seconds for Auth Service...
timeout /t 30 /nobreak
echo.

echo ========================================
echo Stage 4: Starting Product and Cart Services...
echo ========================================
docker-compose -f docker-compose-optimized.yml up -d productservice cartservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
echo.

echo ========================================
echo Stage 5: Starting API Gateway...
echo ========================================
docker-compose -f docker-compose-optimized.yml up -d apigateway
echo Waiting 20 seconds for API Gateway...
timeout /t 20 /nobreak
echo.

echo ========================================
echo Checking Service Status...
echo ========================================
docker-compose -f docker-compose-optimized.yml ps
echo.

echo ========================================
echo Minimal Backend Started!
echo ========================================
echo.
echo Services Running:
echo - MySQL:          http://localhost:3307
echo - Eureka:         http://localhost:8761
echo - API Gateway:    http://localhost:8090
echo - Auth Service:   http://localhost:8087
echo - Product Service: http://localhost:8082
echo - Cart Service:   http://localhost:8084
echo.
echo ========================================
echo Next Steps:
echo ========================================
echo 1. Open Eureka Dashboard: http://localhost:8761
echo    (Should show 4-5 services registered)
echo.
echo 2. Test JWT Authentication:
echo    Run: test-jwt-minimal.cmd
echo.
echo 3. View logs:
echo    docker-compose -f docker-compose-optimized.yml logs -f [service-name]
echo.
echo 4. Stop services:
echo    docker-compose -f docker-compose-optimized.yml down
echo.
pause
