@echo off
echo ========================================
echo JWT Authentication Testing (Minimal Setup)
echo ========================================
echo.

echo [TEST 1] Creating a test user...
echo.
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\",\"email\":\"test@example.com\",\"roles\":\"ROLE_USER\"}"
echo.
echo.

echo [TEST 2] Signing in to get JWT token...
echo Expected: JSON with token, username, roles
echo.
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\"}"
echo.
echo.

echo ========================================
echo [TEST 3] Creating admin user...
echo ========================================
echo.
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\",\"email\":\"admin@example.com\",\"roles\":\"ROLE_ADMIN\"}"
echo.
echo.

echo [TEST 4] Admin signin...
echo.
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
echo.
echo.

echo ========================================
echo [TEST 5] Testing Product Service...
echo ========================================
echo.
echo Getting all products:
curl http://localhost:8090/products
echo.
echo.

echo ========================================
echo Manual Testing Instructions:
echo ========================================
echo.
echo 1. Copy the "token" value from signin response above
echo.
echo 2. Test protected endpoint:
echo    curl -X GET http://localhost:8090/user/testuser -H "Authorization: Bearer YOUR_TOKEN"
echo.
echo 3. Create a product (use admin token):
echo    curl -X POST http://localhost:8090/products -H "Content-Type: application/json" -H "Authorization: Bearer ADMIN_TOKEN" -d "{\"name\":\"Test Product\",\"price\":99.99,\"quantity\":10,\"category\":\"Electronics\"}"
echo.
echo 4. Add to cart (use user token):
echo    curl -X POST http://localhost:8090/cart/add -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"productId\":1,\"quantity\":2\"}"
echo.
echo 5. View cart:
echo    curl http://localhost:8090/cart/testuser
echo.

pause
