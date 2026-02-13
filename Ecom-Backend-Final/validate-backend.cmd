@echo off
REM Backend Validation Script - Checks all prerequisites
echo ========================================
echo Backend Validation Script
echo ========================================
echo.

set ERROR_COUNT=0

echo [1] Checking Docker installation...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ✗ Docker is not installed or not in PATH
    set /a ERROR_COUNT+=1
) else (
    docker --version
    echo ✓ Docker is installed
)
echo.

echo [2] Checking Docker Compose...
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ✗ Docker Compose is not installed
    set /a ERROR_COUNT+=1
) else (
    docker-compose --version
    echo ✓ Docker Compose is installed
)
echo.

echo [3] Checking if Docker is running...
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo ✗ Docker daemon is not running
    set /a ERROR_COUNT+=1
) else (
    echo ✓ Docker daemon is running
)
echo.

echo [4] Checking required Dockerfiles...
set MISSING_DOCKERFILES=0
for %%D in (eureka-server apigateway authservice productservice orderservice cartservice categoryservice notificationservice) do (
    if not exist "%%D\Dockerfile" (
        echo ✗ Missing: %%D\Dockerfile
        set /a MISSING_DOCKERFILES+=1
    ) else (
        echo ✓ Found: %%D\Dockerfile
    )
)
if exist "paymentservice\stripepayment\stripepayment\Dockerfile" (
    echo ✓ Found: paymentservice\stripepayment\stripepayment\Dockerfile
) else (
    echo ✗ Missing: paymentservice\stripepayment\stripepayment\Dockerfile
    set /a MISSING_DOCKERFILES+=1
)
if %MISSING_DOCKERFILES% gtr 0 (
    set /a ERROR_COUNT+=1
)
echo.

echo [5] Checking pom.xml files...
set MISSING_POMS=0
for %%D in (eureka-server apigateway authservice productservice orderservice cartservice categoryservice notificationservice) do (
    if not exist "%%D\pom.xml" (
        echo ✗ Missing: %%D\pom.xml
        set /a MISSING_POMS+=1
    ) else (
        echo ✓ Found: %%D\pom.xml
    )
)
if exist "paymentservice\stripepayment\stripepayment\pom.xml" (
    echo ✓ Found: paymentservice\stripepayment\stripepayment\pom.xml
) else (
    echo ✗ Missing: paymentservice\stripepayment\stripepayment\pom.xml
    set /a MISSING_POMS+=1
)
if %MISSING_POMS% gtr 0 (
    set /a ERROR_COUNT+=1
)
echo.

echo [6] Checking docker-compose.yml...
if not exist "docker-compose.yml" (
    echo ✗ docker-compose.yml not found
    set /a ERROR_COUNT+=1
) else (
    echo ✓ docker-compose.yml found
)
echo.

echo [7] Checking init-databases.sql...
if not exist "init-databases.sql" (
    echo ✗ init-databases.sql not found
    set /a ERROR_COUNT+=1
) else (
    echo ✓ init-databases.sql found
)
echo.

echo [8] Checking available ports...
netstat -ano | findstr ":3307 " >nul
if %errorlevel% equ 0 (
    echo ⚠ Port 3307 (MySQL) is already in use
)
netstat -ano | findstr ":8761 " >nul
if %errorlevel% equ 0 (
    echo ⚠ Port 8761 (Eureka) is already in use
)
netstat -ano | findstr ":8090 " >nul
if %errorlevel% equ 0 (
    echo ⚠ Port 8090 (API Gateway) is already in use
)
netstat -ano | findstr ":9092 " >nul
if %errorlevel% equ 0 (
    echo ⚠ Port 9092 (Kafka) is already in use
)
echo ✓ Port check completed
echo.

echo ========================================
echo Validation Summary
echo ========================================
if %ERROR_COUNT% equ 0 (
    echo ✓ All checks passed! Ready to build and run.
    echo.
    echo Run: test-backend.cmd to start the backend
) else (
    echo ✗ Found %ERROR_COUNT% error(s). Please fix them before proceeding.
)
echo.

pause
