@echo off
REM JWT Authentication Testing Script
echo ========================================
echo JWT Authentication Testing
echo ========================================
echo.

echo [TEST 1] Creating a test user...
curl -X POST http://localhost:8090/signup ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"testuser\",\"password\":\"test123\",\"email\":\"test@example.com\",\"roles\":\"ROLE_USER\"}"
echo.
echo.

echo [TEST 2] Signing in to get JWT token...
echo Response should contain: token, username, roles
curl -X POST http://localhost:8090/signin ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"testuser\",\"password\":\"test123\"}"
echo.
echo.

echo ========================================
echo Manual JWT Testing Instructions:
echo ========================================
echo.
echo 1. Copy the "token" value from the signin response above
echo 2. Use it in Authorization header for protected endpoints:
echo    Authorization: Bearer YOUR_TOKEN_HERE
echo.
echo Example protected endpoint test:
echo curl -X GET http://localhost:8090/user/testuser ^
echo   -H "Authorization: Bearer YOUR_TOKEN_HERE"
echo.
echo ========================================
echo Admin User Testing:
echo ========================================
echo.
echo [TEST 3] Creating admin user...
curl -X POST http://localhost:8090/signup ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"admin\",\"password\":\"admin123\",\"email\":\"admin@example.com\",\"roles\":\"ROLE_ADMIN\"}"
echo.
echo.

echo [TEST 4] Admin signin...
curl -X POST http://localhost:8090/signin ^
  -H "Content-Type: application/json" ^
  -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
echo.
echo.

pause
