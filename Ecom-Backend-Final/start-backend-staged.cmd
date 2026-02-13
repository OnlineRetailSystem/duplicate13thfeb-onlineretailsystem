@echo off
echo ========================================
echo Staged Backend Startup (Reduced CPU Load)
echo ========================================
echo.

echo Stopping any existing containers...
docker-compose down
echo.

echo ========================================
echo STAGE 1: Infrastructure (MySQL, Zookeeper, Kafka)
echo ========================================
docker-compose up -d mysql zookeeper
echo Waiting 30 seconds for MySQL and Zookeeper...
timeout /t 30 /nobreak
echo.

docker-compose up -d kafka
echo Waiting 30 seconds for Kafka...
timeout /t 30 /nobreak
echo.

echo ========================================
echo STAGE 2: Service Registry (Eureka)
echo ========================================
docker-compose up -d eureka-server
echo Waiting 30 seconds for Eureka...
timeout /t 30 /nobreak
echo.

echo ========================================
echo STAGE 3: Core Services (Auth, Product, Cart)
echo ========================================
docker-compose up -d authservice productservice cartservice
echo Waiting 30 seconds for core services...
timeout /t 30 /nobreak
echo.

echo ========================================
echo STAGE 4: Additional Services (Order, Category)
echo ========================================
docker-compose up -d orderservice categoryservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
echo.

echo ========================================
echo STAGE 5: Supporting Services (Payment, Notification)
echo ========================================
docker-compose up -d paymentservice notificationservice
echo Waiting 20 seconds...
timeout /t 20 /nobreak
echo.

echo ========================================
echo STAGE 6: API Gateway
echo ========================================
docker-compose up -d apigateway
echo Waiting 20 seconds for API Gateway...
timeout /t 20 /nobreak
echo.

echo ========================================
echo Checking Service Status
echo ========================================
docker-compose ps
echo.

echo ========================================
echo Backend Services Started
echo ========================================
echo.
echo Eureka Dashboard: http://localhost:8761
echo API Gateway: http://localhost:8090
echo.
echo To view logs: docker-compose logs -f [service-name]
echo To stop all: docker-compose down
echo.
pause
