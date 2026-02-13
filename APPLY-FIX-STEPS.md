# Apply Authentication Fix - Step by Step

## Overview
This guide walks you through applying the authentication fixes and testing them.

## What Was Fixed

1. ✅ AdminLogin now authenticates with backend and gets JWT token
2. ✅ API Gateway JWT filter applied to all protected routes
3. ✅ Public GET requests allowed for product browsing
4. ✅ EditProduct component uses authentication helper
5. ✅ Role verification checks for "ROLE_ADMIN"

## Step 1: Verify Changes Are in Place

All code changes have been applied to these files:

### Backend Files
- ✅ `Ecom-Backend-Final/apigateway/src/main/resources/application.properties`
- ✅ `Ecom-Backend-Final/apigateway/src/main/java/com/ecom/apigateway/filter/JwtAuthenticationFilter.java`
- ✅ `Ecom-Backend-Final/apigateway/src/main/java/com/ecom/apigateway/config/SecurityConfig.java`

### Frontend Files
- ✅ `frontend/src/components/AdminLogin/AdminLogin.jsx`
- ✅ `frontend/src/components/EditProduct/EditProduct.jsx`

## Step 2: Rebuild API Gateway

The API Gateway needs to be rebuilt to apply the Java changes.

```cmd
cd Ecom-Backend-Final

# Stop API Gateway
docker-compose stop apigateway

# Rebuild API Gateway
docker-compose build apigateway

# Start API Gateway
docker-compose up -d apigateway

# Verify it's running
docker logs ecom-apigateway --tail 50
```

**Expected output:**
```
Started ApigatewayApplication in X.XXX seconds
```

## Step 3: Verify All Backend Services Are Running

```cmd
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

**Expected services:**
- ✅ ecom-apigateway (port 8090)
- ✅ ecom-authservice (port 8081)
- ✅ ecom-productservice (port 8082)
- ✅ ecom-mysql (port 3307)
- ✅ ecom-kafka
- ✅ ecom-zookeeper
- ✅ eureka-server (port 8761)

**If any service is not running:**
```cmd
docker-compose up -d [service-name]
```

## Step 4: Verify Admin User Exists

```cmd
docker exec -it ecom-mysql mysql -uroot -proot -e "SELECT username, email, roles FROM authservice.users WHERE username='admin';"
```

**Expected output:**
```
+----------+----------------+------------+
| username | email          | roles      |
+----------+----------------+------------+
| admin    | admin@ecom.com | ROLE_ADMIN |
+----------+----------------+------------+
```

**If admin user doesn't exist:**
```cmd
# Restart auth service to trigger DataInitializer
docker-compose restart authservice

# Wait 10 seconds, then check again
docker exec -it ecom-mysql mysql -uroot -proot -e "SELECT username, email, roles FROM authservice.users WHERE username='admin';"
```

## Step 5: Start Frontend

```cmd
cd frontend

# Install dependencies if needed
npm install

# Start development server
npm run dev
```

**Expected output:**
```
VITE v5.x.x  ready in XXX ms

➜  Local:   http://localhost:5173/
➜  Network: use --host to expose
```

## Step 6: Test Authentication Flow

### Test 1: Public Browsing (No Login)

1. Open browser to `http://localhost:5173`
2. Products should be visible on homepage
3. Open browser DevTools → Console
4. Should see NO 401 errors

**✅ PASS:** Products load without authentication
**❌ FAIL:** See 401 errors → Check API Gateway logs

---

### Test 2: Admin Login

1. Navigate to `http://localhost:5173/adminlogin`
2. Enter credentials:
   - Username: `admin`
   - Password: `admin123`
3. Click "Login"
4. Open browser DevTools → Console

**Expected console output:**
```
Admin login response: {token: "eyJhbGc...", username: "admin", roles: "ROLE_ADMIN", message: "Login successful"}
Admin JWT token stored: eyJhbGc...
```

5. Check localStorage:
```javascript
localStorage.getItem('token')      // Should return JWT string
localStorage.getItem('username')   // Should return "admin"
localStorage.getItem('roles')      // Should return "ROLE_ADMIN"
```

**✅ PASS:** Redirected to `/admindashboard` with token stored
**❌ FAIL:** See error message → Check auth service logs

---

### Test 3: Add Product

1. From admin dashboard, click "Add Product"
2. Fill in form:
   - Name: `Test Product`
   - Price: `999`
   - Quantity: `10`
   - Category: `Electronics`
3. Click "Add Product"
4. Open browser DevTools → Network tab
5. Find POST request to `http://localhost:8090/products`
6. Check Request Headers

**Expected headers:**
```
Authorization: Bearer eyJhbGc...
Content-Type: application/json
```

**✅ PASS:** Product created, redirected to admin dashboard
**❌ FAIL:** 401 error → Check if Authorization header is present

---

### Test 4: Edit Product

1. From admin dashboard, click "Edit" on any product
2. Change any field (e.g., price)
3. Click "Save"
4. Check Network tab for PUT request

**Expected:**
- PUT to `http://localhost:8090/products/{id}`
- Authorization header present
- Status: 200 OK

**✅ PASS:** Product updated successfully
**❌ FAIL:** 401 error → Check EditProduct component

---

### Test 5: Delete Product

1. From admin dashboard, click "Delete" on any product
2. Confirm deletion
3. Check Network tab for DELETE request

**Expected:**
- DELETE to `http://localhost:8090/products/{id}`
- Authorization header present
- Status: 204 No Content

**✅ PASS:** Product deleted successfully
**❌ FAIL:** 401 error → Check AdminDashboard component

---

## Step 7: Verify Security

Test that unauthorized requests are blocked:

1. Open browser console
2. Clear localStorage:
```javascript
localStorage.clear();
```

3. Try to add product without authentication:
```javascript
fetch('http://localhost:8090/products', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    name: 'Unauthorized Product',
    price: 1,
    quantity: 1,
    category: 'Test'
  })
})
.then(r => r.json())
.then(console.log);
```

**Expected response:**
```json
{
  "error": "Unauthorized",
  "message": "Invalid or missing JWT token"
}
```

**✅ PASS:** Request blocked with 401
**❌ FAIL:** Request succeeds → Security not working!

---

## Troubleshooting

### Problem: API Gateway won't start

**Check logs:**
```cmd
docker logs ecom-apigateway
```

**Common issues:**
- Port 8090 already in use
- Eureka server not reachable
- Configuration syntax error

**Solution:**
```cmd
# Stop all services
docker-compose down

# Start infrastructure first
docker-compose up -d mysql zookeeper kafka eureka-server

# Wait 30 seconds, then start services
docker-compose up -d
```

---

### Problem: 401 on all requests

**Diagnosis:**
```cmd
# Check if JWT filter is applied
docker logs ecom-apigateway | grep JwtAuthenticationFilter

# Check JWT secret
docker exec ecom-apigateway cat /app/application.properties | grep jwt.secret
```

**Solution:**
1. Verify JWT secret matches in apigateway and authservice
2. Rebuild API Gateway: `docker-compose build apigateway`
3. Restart: `docker-compose up -d apigateway`

---

### Problem: CORS errors

**Symptoms:**
```
Access to fetch has been blocked by CORS policy
```

**Solution:**
1. Check your frontend port (e.g., 5173)
2. Verify it's in `CorsConfig.java` allowed origins
3. Rebuild API Gateway if you made changes
4. Clear browser cache

---

### Problem: Admin user doesn't exist

**Create manually:**
```cmd
docker exec -it ecom-authservice bash

# Inside container
curl -X POST http://localhost:8081/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123",
    "email": "admin@ecom.com",
    "firstName": "Admin",
    "lastName": "User",
    "roles": "ROLE_ADMIN"
  }'
```

**Or update existing user:**
```cmd
docker exec -it ecom-mysql mysql -uroot -proot authservice -e "
UPDATE users SET roles='ROLE_ADMIN' WHERE username='admin';
"
```

---

## Success Checklist

After completing all steps, verify:

- [ ] API Gateway is running on port 8090
- [ ] Auth service is running on port 8081
- [ ] Product service is running on port 8082
- [ ] Admin user exists with ROLE_ADMIN
- [ ] Frontend is running on port 5173
- [ ] Public browsing works without login
- [ ] Admin can login and get JWT token
- [ ] Admin can add products (no 401 error)
- [ ] Admin can edit products (no 401 error)
- [ ] Admin can delete products (no 401 error)
- [ ] Unauthorized requests return 401
- [ ] No CORS errors in browser console

## Quick Commands Reference

```cmd
# Rebuild and restart API Gateway
cd Ecom-Backend-Final
docker-compose build apigateway
docker-compose up -d apigateway

# Check API Gateway logs
docker logs ecom-apigateway --tail 50 -f

# Check auth service logs
docker logs ecom-authservice --tail 50 -f

# Restart all services
docker-compose restart

# Stop all services
docker-compose down

# Start all services
docker-compose up -d

# Check service status
docker ps

# Check admin user
docker exec -it ecom-mysql mysql -uroot -proot -e "SELECT * FROM authservice.users WHERE username='admin';"

# Start frontend
cd frontend
npm run dev
```

## Next Steps

Once all tests pass:

1. ✅ Document the admin credentials for your team
2. ✅ Consider adding frontend route guards
3. ✅ Implement token refresh mechanism
4. ✅ Add proper error handling and user feedback
5. ✅ Set up monitoring and logging
6. ✅ Create production deployment guide

## Support

If you encounter issues not covered here:

1. Check the detailed guides:
   - `FRONTEND-AUTH-FIX-SUMMARY.md` - Complete technical details
   - `TEST-AUTHENTICATION.md` - Comprehensive testing guide
   - `QUICK-FIX-REFERENCE.md` - Quick reference card

2. Check service logs:
   ```cmd
   docker logs ecom-apigateway
   docker logs ecom-authservice
   docker logs ecom-productservice
   ```

3. Verify network connectivity:
   ```cmd
   docker network inspect ecom-backend-final_ecom-network
   ```

4. Test direct service access:
   ```cmd
   curl http://localhost:8090/actuator/health
   curl http://localhost:8081/actuator/health
   curl http://localhost:8082/actuator/health
   ```
