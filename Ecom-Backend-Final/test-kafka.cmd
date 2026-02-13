@echo off
REM Kafka Integration Testing Script
echo ========================================
echo Kafka Integration Testing
echo ========================================
echo.

echo [TEST 1] Checking Kafka container...
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
echo.

echo [TEST 2] Creating a test user (triggers Kafka event)...
curl -X POST http://localhost:8090/signup ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"kafkatest\",\"password\":\"test123\",\"email\":\"kafka@example.com\",\"roles\":\"ROLE_USER\"}"
echo.
echo.

echo [TEST 3] Signing in (triggers Kafka event)...
curl -X POST http://localhost:8090/signin ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"kafkatest\",\"password\":\"test123\"}"
echo.
echo.

echo [TEST 4] Checking Auth Service logs for Kafka producer...
echo Looking for "Published USER_REGISTERED event" or "Published USER_LOGGED_IN event"
docker-compose logs authservice | findstr /C:"Published" /C:"Kafka" /C:"event"
echo.

echo [TEST 5] Checking Notification Service logs for Kafka consumer...
echo Looking for "Received" or "Consumed" messages
docker-compose logs notificationservice | findstr /C:"Received" /C:"Consumed" /C:"event"
echo.

echo ========================================
echo Kafka Topics Check
echo ========================================
echo.
echo Listing all Kafka topics:
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
echo.

echo ========================================
echo Manual Kafka Testing:
echo ========================================
echo.
echo To view real-time Kafka messages:
echo docker exec ecom-kafka kafka-console-consumer --bootstrap-server localhost:9092 --topic user-events --from-beginning
echo.
echo To check consumer groups:
echo docker exec ecom-kafka kafka-consumer-groups --bootstrap-server localhost:9092 --list
echo.

pause
