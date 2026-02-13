# Quick Fix Reference - Frontend Auth Issues

## Problem
Frontend getting `401 Unauthorized` when calling backend APIs after dockerization.

## Root Causes
1. ❌ Admin login didn't authenticate with backend (no JWT token)
2. ❌ JWT filter not applied to API Gateway routes
3. ❌ All endpoints required auth (couldn't browse products)
4. ❌ Some components not sending auth headers

## Solutions Applied

### 1. AdminLogin - Now Authenticates with Backend
**File:** `frontend/src/components/AdminLogin/AdminLogin.jsx`

**Before:**
```javascript
if (username === "admin" && pw === "admin12345") {
  navigate("/admindashboard");
}
```

**After:**
```javascript
const res = await fetch(`${AUTH_SERVICE_URL}/signin`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ username, password: pw }),
});
const responseData = await res.json();
localStorage.setItem("token", responseData.token);
```

### 2. API Gateway - JWT Filter Applied
**File:** `Ecom-Backend-Final/apigateway/src/main/resources/application.properties`

**Added to each protected route:**
```properties
spring.cloud.gateway.routes[1].filters[0]=JwtAuthenticationFilter
spring.cloud.gateway.routes[2].filters[0]=JwtAuthenticationFilter
# ... etc for all routes except auth
```

### 3. Public Browsing - GET Requests Allowed
**File:** `Ecom-Backend-Final/apigateway/src/main/java/com/ecom/apigateway/filter/JwtAuthenticationFilter.java`

**Added:**
```java
private boolean isPublicEndpoint(String path, String method) {
    if ("GET".equals(method)) {
        return path.startsWith("/products") || 
               path.startsWith("/categories");
    }
    return false;
}
```

**File:** `Ecom-Backend-Final/apigateway/src/main/java/com/ecom/apigateway/config/SecurityConfig.java`

**Added:**
```java
.pathMatchers(HttpMethod.GET, "/products/**", "/categories/**").permitAll()
```

### 4. EditProduct - Uses Auth Helper
**File:** `frontend/src/components/EditProduct/EditProduct.jsx`

**Changed from:**
```javascript
fetch(`${PRODUCT_SERVICE_URL}/products/${productId}`, {
  method: "PUT",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify(...)
})
```

**To:**
```javascript
apiCall(`${PRODUCT_SERVICE_URL}/products/${productId}`, {
  method: "PUT",
  body: JSON.stringify(...)
})
```

## How to Apply

### Backend Changes
```cmd
cd Ecom-Backend-Final
docker-compose restart apigateway
```

### Frontend Changes
```cmd
cd frontend
# Changes already in code, just refresh browser
```

## Quick Test

### Test Admin Add Product
```javascript
// 1. Login as admin at /adminlogin
// 2. Check localStorage has token:
localStorage.getItem('token')  // Should return JWT string

// 3. Try adding product - should work now!
```

### Test Public Browsing
```javascript
// 1. Open browser without login
// 2. Browse products - should work
// 3. Try to add product - should get 401 (correct!)
```

## Files Changed Summary

| File | Change |
|------|--------|
| `frontend/src/components/AdminLogin/AdminLogin.jsx` | Backend auth + JWT storage |
| `frontend/src/components/EditProduct/EditProduct.jsx` | Use apiCall helper |
| `apigateway/application.properties` | Apply JWT filter to routes |
| `apigateway/filter/JwtAuthenticationFilter.java` | Allow public GET requests |
| `apigateway/config/SecurityConfig.java` | Permit public browsing |

## Expected Behavior After Fix

| Action | Auth Required | Expected Result |
|--------|---------------|-----------------|
| Browse products (GET) | ❌ No | ✅ Works |
| View product details (GET) | ❌ No | ✅ Works |
| Add product (POST) | ✅ Yes (ADMIN) | ✅ Works with token |
| Edit product (PUT) | ✅ Yes (ADMIN) | ✅ Works with token |
| Delete product (DELETE) | ✅ Yes (ADMIN) | ✅ Works with token |
| Add to cart (POST) | ✅ Yes (USER) | ✅ Works with token |
| Place order (POST) | ✅ Yes (USER) | ✅ Works with token |

## Troubleshooting One-Liners

```bash
# Check if API Gateway is running
docker ps | grep apigateway

# Restart API Gateway
docker-compose restart apigateway

# Check API Gateway logs
docker logs ecom-apigateway

# Test JWT token in browser console
localStorage.getItem('token')

# Test API call with token
fetch('http://localhost:8090/products', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ' + localStorage.getItem('token')
  },
  body: JSON.stringify({name: 'Test', price: 100, quantity: 1, category: 'Test'})
})
```
