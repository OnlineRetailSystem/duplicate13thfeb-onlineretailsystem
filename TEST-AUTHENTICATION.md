# Authentication Testing Guide

## Test Credentials

### Admin User
- **Username:** `admin`
- **Password:** `admin123`
- **Role:** `ROLE_ADMIN`
- **Access:** Full admin dashboard, add/edit/delete products

### Test User
- **Username:** `testuser`
- **Password:** `test123`
- **Role:** `ROLE_USER`
- **Access:** Browse products, add to cart, place orders

## Pre-Test Setup

### 1. Start Backend Services
```cmd
cd Ecom-Backend-Final
docker-compose up -d
```

Wait for all services to be healthy (check with `docker ps`).

### 2. Verify API Gateway is Running
```cmd
docker logs ecom-apigateway
```
Should see: "Started ApigatewayApplication"

### 3. Start Frontend
```cmd
cd frontend
npm run dev
```
Frontend should be available at `http://localhost:5173`

## Test Scenarios

### ✅ Test 1: Public Product Browsing (No Authentication)

**Steps:**
1. Open browser to `http://localhost:5173`
2. Do NOT login
3. Browse the homepage - products should be visible
4. Click on a product to view details

**Expected Results:**
- ✅ Products load and display
- ✅ Product details page works
- ✅ No 401 errors in browser console
- ✅ No "Failed to fetch" errors

**If Failed:**
- Check API Gateway logs: `docker logs ecom-apigateway`
- Verify SecurityConfig allows GET requests
- Check browser Network tab for CORS errors

---

### ✅ Test 2: Regular User Login

**Steps:**
1. Click "Sign In" button
2. Enter credentials:
   - Username: `testuser`
   - Password: `test123`
3. Click "Sign In"

**Expected Results:**
- ✅ Redirected to `/dashboard`
- ✅ Browser console shows: "JWT token stored: [token string]"
- ✅ localStorage contains:
  ```javascript
  localStorage.getItem('token')      // JWT string
  localStorage.getItem('username')   // "testuser"
  localStorage.getItem('roles')      // "ROLE_USER"
  ```

**Verify in Browser Console:**
```javascript
console.log('Token:', localStorage.getItem('token'));
console.log('Username:', localStorage.getItem('username'));
console.log('Roles:', localStorage.getItem('roles'));
```

**If Failed:**
- Check auth service logs: `docker logs ecom-authservice`
- Verify user exists in database
- Check Network tab for /signin request/response

---

### ✅ Test 3: Admin Login

**Steps:**
1. Navigate to `http://localhost:5173/adminlogin`
2. Enter credentials:
   - Username: `admin`
   - Password: `admin123`
3. Click "Login"

**Expected Results:**
- ✅ Redirected to `/admindashboard`
- ✅ Browser console shows: "Admin JWT token stored: [token string]"
- ✅ localStorage contains:
  ```javascript
  localStorage.getItem('token')      // JWT string
  localStorage.getItem('username')   // "admin"
  localStorage.getItem('roles')      // "ROLE_ADMIN"
  ```
- ✅ Admin dashboard displays with products grouped by category
- ✅ "Add Product", "Edit", and "Delete" buttons visible

**If Failed:**
- Check if error message appears
- Verify admin user exists: `docker exec -it ecom-mysql mysql -uroot -proot -e "SELECT * FROM authservice.users WHERE username='admin';"`
- Check auth service response in Network tab

---

### ✅ Test 4: Add Product (Admin Only)

**Prerequisites:** Must be logged in as admin

**Steps:**
1. From admin dashboard, click "Add Product" button
2. Fill in the form:
   - **Name:** `Test Laptop`
   - **Description:** `High performance laptop for testing`
   - **Price:** `1299.99`
   - **Quantity:** `50`
   - **Category:** `Electronics`
   - **Image URL:** `https://via.placeholder.com/300` (optional)
3. Click "Add Product"

**Expected Results:**
- ✅ Redirected back to `/admindashboard`
- ✅ New product appears in Electronics category
- ✅ No 401 errors
- ✅ No "Failed to add product" error

**Verify in Browser Console:**
```javascript
// Check the POST request in Network tab
// Headers should include:
// Authorization: Bearer [your-jwt-token]
// Content-Type: application/json
```

**If Failed:**
- Open browser DevTools → Network tab
- Look for POST request to `http://localhost:8090/products`
- Check if Authorization header is present
- Verify response status and body
- Check API Gateway logs for JWT validation errors

---

### ✅ Test 5: Edit Product (Admin Only)

**Prerequisites:** Must be logged in as admin

**Steps:**
1. From admin dashboard, find any product
2. Click "Edit" button
3. Modify any field (e.g., change price to `999.99`)
4. Click "Save" or "Update Product"

**Expected Results:**
- ✅ Redirected back to `/admindashboard`
- ✅ Product shows updated information
- ✅ No 401 errors
- ✅ No "Failed to update product" error

**Verify in Network Tab:**
- PUT request to `http://localhost:8090/products/{id}`
- Authorization header present
- Status: 200 OK

**If Failed:**
- Check if apiCall helper is being used
- Verify JWT token is still valid (not expired)
- Check product service logs: `docker logs ecom-productservice`

---

### ✅ Test 6: Delete Product (Admin Only)

**Prerequisites:** Must be logged in as admin

**Steps:**
1. From admin dashboard, find any product
2. Click "Delete" button
3. Confirm deletion in popup

**Expected Results:**
- ✅ Product removed from dashboard
- ✅ Page refreshes automatically
- ✅ No 401 errors

**Verify in Network Tab:**
- DELETE request to `http://localhost:8090/products/{id}`
- Authorization header present
- Status: 204 No Content

---

### ✅ Test 7: Unauthorized Access (Security Test)

**Steps:**
1. Logout or clear localStorage:
   ```javascript
   localStorage.clear();
   ```
2. Open browser console and try to add product directly:
   ```javascript
   fetch('http://localhost:8090/products', {
     method: 'POST',
     headers: { 'Content-Type': 'application/json' },
     body: JSON.stringify({
       name: 'Hacker Product',
       price: 1,
       quantity: 1,
       category: 'Test'
     })
   }).then(r => r.json()).then(console.log);
   ```

**Expected Results:**
- ✅ Status: 401 Unauthorized
- ✅ Response body:
  ```json
  {
    "error": "Unauthorized",
    "message": "Invalid or missing JWT token"
  }
  ```

**This confirms security is working correctly!**

---

### ✅ Test 8: Token Expiration (Optional)

**Steps:**
1. Login as admin
2. Wait for token to expire (check JWT expiration time in JwtUtil.java)
3. Try to add/edit/delete product

**Expected Results:**
- ✅ Should get 401 Unauthorized
- ✅ User should be prompted to login again

**Note:** Default JWT expiration is typically 1 hour. You can modify this in `JwtUtil.java` for testing.

---

### ✅ Test 9: Role-Based Access Control

**Steps:**
1. Login as regular user (`testuser/test123`)
2. Try to access admin dashboard: `http://localhost:5173/admindashboard`
3. Try to access add product: `http://localhost:5173/add-product`

**Expected Results:**
- Frontend may allow navigation (no frontend route guards)
- But API calls should fail if backend enforces role-based access
- Consider adding frontend route guards for better UX

**Recommendation:** Add role-based route guards in frontend:
```javascript
// In App.jsx or router configuration
const ProtectedRoute = ({ children, requiredRole }) => {
  const roles = localStorage.getItem('roles');
  if (!roles || !roles.includes(requiredRole)) {
    return <Navigate to="/signin" />;
  }
  return children;
};
```

---

## Common Issues and Solutions

### Issue: 401 Unauthorized on all requests

**Diagnosis:**
```javascript
// Check if token exists
console.log('Token:', localStorage.getItem('token'));

// Check if token is being sent
// Open Network tab → Select request → Headers → Request Headers
// Look for: Authorization: Bearer [token]
```

**Solutions:**
1. Verify you're logged in and token exists
2. Check if apiCall helper is being used
3. Restart API Gateway: `docker-compose restart apigateway`
4. Clear browser cache and localStorage, then login again

---

### Issue: CORS errors

**Symptoms:**
```
Access to fetch at 'http://localhost:8090/products' from origin 'http://localhost:5173' 
has been blocked by CORS policy
```

**Solutions:**
1. Check if your frontend port is in CorsConfig.java allowed origins
2. Restart API Gateway after CORS config changes
3. Verify CORS filter is loaded before security filter

**Add your port to CorsConfig.java:**
```java
corsConfig.setAllowedOrigins(Arrays.asList(
    "http://localhost:3000",
    "http://localhost:5173",  // ← Your frontend port
    "http://localhost:80"
));
```

---

### Issue: "Failed to fetch" errors

**Possible Causes:**
1. Backend service not running
2. Network connectivity issue
3. CORS blocking request
4. API Gateway not routing correctly

**Diagnosis:**
```cmd
# Check if API Gateway is running
docker ps | grep apigateway

# Check API Gateway logs
docker logs ecom-apigateway --tail 50

# Test direct API call
curl -X GET http://localhost:8090/products
```

---

### Issue: Admin login shows "Access denied"

**Cause:** User doesn't have ROLE_ADMIN

**Solutions:**
1. Verify admin user exists:
   ```cmd
   docker exec -it ecom-mysql mysql -uroot -proot -e "SELECT username, roles FROM authservice.users WHERE username='admin';"
   ```

2. If admin doesn't exist, create manually:
   ```cmd
   docker exec -it ecom-mysql mysql -uroot -proot authservice -e "
   INSERT INTO users (username, password, email, first_name, last_name, roles) 
   VALUES ('admin', '\$2a\$10\$...[bcrypt hash]...', 'admin@ecom.com', 'Admin', 'User', 'ROLE_ADMIN');
   "
   ```

3. Or restart auth service to trigger DataInitializer:
   ```cmd
   docker-compose restart authservice
   ```

---

### Issue: Token validation fails

**Symptoms:** 401 errors even with valid token

**Diagnosis:**
```cmd
# Check JWT secret matches in both services
docker exec ecom-apigateway cat /app/application.properties | grep jwt.secret
docker exec ecom-authservice cat /app/application.properties | grep jwt.secret
```

**Solution:** Ensure `jwt.secret` is identical in:
- `apigateway/src/main/resources/application.properties`
- `authservice/src/main/resources/application.properties`

---

## Success Criteria

All tests should pass with these results:

- ✅ Public browsing works without authentication
- ✅ User login stores JWT token
- ✅ Admin login verifies ROLE_ADMIN
- ✅ Add product includes Authorization header
- ✅ Edit product includes Authorization header
- ✅ Delete product includes Authorization header
- ✅ Unauthorized requests return 401
- ✅ No CORS errors
- ✅ No "Failed to fetch" errors

## Next Steps After Testing

1. **Add Frontend Route Guards:** Protect admin routes from unauthorized access
2. **Implement Token Refresh:** Auto-refresh tokens before expiration
3. **Add Loading States:** Show loading indicators during API calls
4. **Error Handling:** Display user-friendly error messages
5. **Logout Functionality:** Clear tokens and redirect to login
6. **Session Management:** Handle token expiration gracefully
7. **Audit Logging:** Log all admin actions for security

## Monitoring Commands

```cmd
# Watch API Gateway logs in real-time
docker logs -f ecom-apigateway

# Watch Auth Service logs
docker logs -f ecom-authservice

# Watch Product Service logs
docker logs -f ecom-productservice

# Check all service health
docker ps --format "table {{.Names}}\t{{.Status}}"

# Restart all services
docker-compose restart

# Rebuild and restart specific service
docker-compose up -d --build apigateway
```
