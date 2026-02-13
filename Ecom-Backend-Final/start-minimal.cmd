@echo off
echo ========================================
echo Minimal Backend Startup (Low CPU Usage)
echo ========================================
echo.
echo This starts only ESSENTIAL services:
echo - MySQL (Database)
echo - Eureka (Service Registry)
echo - API Gateway
echo - Auth Service (with JWT)
echo - Product Service
echo - Cart Service
echo.
echo Kafka and other services are DISABLED to save CPU
echo.

echo Stopping any existing containers...
docker-compose -f docker-compose-optimized.yml down
echo.

echo Starting MySQL...
docker-compose -f docker-compose-optimized.yml up -d mysql
echo Waiting 30 seconds for MySQL...
timeout /t 30 /nobreak
echo.

echo Starting Eureka Server...
docker-compose -f docker-compose-optimized.yml up -d eureka-server
echo Waiting 40 seconds for Eureka...
timeout /t 40 /nobreak
echo.

echo Starting Auth Service...
docker-compose -f docker-compose-optimized.yml up -d authservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
echo.

echo Starting Product and Cart Services...
docker-compose -f docker-compose-optimized.yml up -d productservice cartservice
echo Waiting 30 seconds...
timeout /t 30 /nobreak
echo.

echo Starting API Gateway...
docker-compose -f docker-compose-optimized.yml up -d apigateway
echo Waiting 20 seconds...
timeout /t 20 /nobreak
echo.

echo ========================================
echo Service Status
echo ========================================
docker-compose -f docker-compose-optimized.yml ps
echo.

echo ========================================
echo Minimal Backend Started
echo ========================================
echo.
echo Eureka Dashboard: http://localhost:8761
echo API Gateway: http://localhost:8090
echo.
echo Services Running:
echo - MySQL: 3307
echo - Eureka: 8761
echo - API Gateway: 8090
echo - Auth Service: 8087
echo - Product Service: 8082
echo - Cart Service: 8084
echo.
echo To add more services later:
echo docker-compose -f docker-compose-optimized.yml up -d [service-name]
echo.
echo To stop: docker-compose -f docker-compose-optimized.yml down
echo.
pause
