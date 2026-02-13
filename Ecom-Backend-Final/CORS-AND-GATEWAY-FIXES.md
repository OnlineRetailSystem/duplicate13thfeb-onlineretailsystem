# CORS and API Gateway Configuration - Complete Guide

## 🎯 Problem Solved

**Before:**
- ❌ CORS errors blocking frontend requests
- ❌ Frontend calling services directly on different ports
- ❌ No centralized entry point
- ❌ No image upload support for products

**After:**
- ✅ All requests go through API Gateway (port 8090)
- ✅ CORS properly configured
- ✅ Single entry point for all services
- ✅ Image URL support added to products
- ✅ JWT/Auth helpers in frontend

## 📋 Changes Made

### 1. API Gateway CORS Configuration

**File:** `apigateway/src/main/java/com/ecom/apigateway/config/CorsConfig.java`

```java
@Configuration
public class CorsConfig {
    @Bean
    public CorsWebFilter corsWebFilter() {
        // Allows requests from frontend
        // Allows all HTTP methods
        // Allows credentials
        // Max age: 1 hour
    }
}
```

**Benefits:**
- Handles preflight OPTIONS requests
- Allows cookies and auth headers
- Supports all HTTP methods
- Works with Spring Cloud Gateway (reactive)

### 2. API Gateway Routes

**File:** `apigateway/src/main/resources/application.properties`

Added explicit routes for all services:

| Route Pattern | Service | Example |
|--------------|---------|---------|
| `/auth/**`, `/signin`, `/signup` | Auth Service | `http://localhost:8090/signin` |
| `/products/**` | Product Service | `http://localhost:8090/products` |
| `/orders/**` | Order Service | `http://localhost:8090/orders` |
| `/cart/**` | Cart Service | `http://localhost:8090/cart` |
| `/categories/**` | Category Service | `http://localhost:8090/categories` |
| `/payments/**` | Payment Service | `http://localhost:8090/payments` |
| `/notifications/**` | Notification Service | `http://localhost:8090/notifications` |

### 3. Backend Services CORS

Added `CorsConfig.java` to each service:
- ✅ authservice
- ✅ productservice
- ✅ orderservice
- ✅ cartservice
- ✅ categoryservice

Each allows requests from:
- `http://localhost:3000` (production frontend)
- `http://localhost:5173` (Vite dev server)
- `http://localhost:8090` (API Gateway)

### 4. Frontend Configuration

**Updated Files:**
- `.env.development` - All URLs point to `http://localhost:8090`
- `.env.production` - All URLs point to `http://localhost:8090`

**Enhanced:** `src/config/api.config.js`

New features:
```javascript
// Get auth headers (JWT or Basic Auth)
getAuthHeaders()

// Make authenticated API calls
apiCall(url, options)

// Build URLs
buildUrl(service, path)
```

### 5. Product Model Enhancement

**File:** `productservice/src/main/java/com/ecom/productservice/models/Product.java`

Added:
```java
@Column(length = 1000)
private String imageUrl;
```

Now products can have image URLs!

## 🚀 How to Use

### Frontend API Calls

**Option 1: Using apiCall helper (Recommended)**

```javascript
import { PRODUCT_SERVICE_URL, apiCall } from '../config/api.config';

// GET with auto auth
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`);
const products = await response.json();

// POST with auto auth
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`, {
  method: 'POST',
  body: JSON.stringify({
    name: 'New Product',
    price: 99.99,
    quantity: 10,
    category: 'Electronics',
    imageUrl: 'https://example.com/image.jpg'
  })
});
```

**Option 2: Using getAuthHeaders**

```javascript
import { PRODUCT_SERVICE_URL, getAuthHeaders } from '../config/api.config';

const response = await fetch(`${PRODUCT_SERVICE_URL}/products`, {
  method: 'GET',
  headers: getAuthHeaders()
});
```

**Option 3: Direct (Not Recommended)**

```javascript
const response = await fetch('http://localhost:8090/products', {
  method: 'GET',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ' + localStorage.getItem('token')
  }
});
```

### Authentication Flow

**1. Login**
```javascript
const response = await fetch('http://localhost:8090/signin', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ username, password })
});

// Store credentials
localStorage.setItem('username', username);
localStorage.setItem('password', password);
// Or store JWT token if implemented
localStorage.setItem('token', data.token);
```

**2. Authenticated Requests**
```javascript
import { apiCall, PRODUCT_SERVICE_URL } from '../config/api.config';

// Automatically includes auth headers
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`);
```

## 🧪 Testing

### 1. Test CORS (Command Line)

```bash
curl -H "Origin: http://localhost:3000" \
     -H "Access-Control-Request-Method: GET" \
     -H "Access-Control-Request-Headers: Content-Type" \
     -X OPTIONS \
     http://localhost:8090/products
```

**Expected Response Headers:**
```
Access-Control-Allow-Origin: http://localhost:3000
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, PATCH, OPTIONS
Access-Control-Allow-Headers: *
Access-Control-Allow-Credentials: true
```

### 2. Test Product API

```bash
# Get all products
curl http://localhost:8090/products

# Add product with image
curl -X POST http://localhost:8090/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Product",
    "price": 99.99,
    "quantity": 10,
    "category": "Electronics",
    "imageUrl": "https://example.com/image.jpg"
  }'

# Get product by ID
curl http://localhost:8090/products/1
```

### 3. Test Auth

```bash
# Register
curl -X POST http://localhost:8090/signup \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123","email":"test@example.com"}'

# Login
curl -X POST http://localhost:8090/signin \
  -H "Content-Type": "application/json" \
  -d '{"username":"test","password":"test123"}'
```

### 4. Test in Browser

Open browser console (F12) and run:

```javascript
// Test CORS
fetch('http://localhost:8090/products')
  .then(r => r.json())
  .then(console.log)
  .catch(console.error);

// Test with auth
import { apiCall, PRODUCT_SERVICE_URL } from './src/config/api.config.js';
apiCall(`${PRODUCT_SERVICE_URL}/products`)
  .then(r => r.json())
  .then(console.log);
```

## 🔧 Troubleshooting

### CORS Errors Still Appearing

**1. Check API Gateway is running**
```bash
docker-compose ps apigateway
curl http://localhost:8090/actuator/health
```

**2. Verify service registration**
- Open http://localhost:8761
- All services should be listed

**3. Check frontend environment**
```javascript
// In browser console
console.log(import.meta.env.VITE_PRODUCT_SERVICE_URL);
// Should output: http://localhost:8090
```

**4. Clear browser cache**
- Hard refresh: `Ctrl+Shift+R` (Windows) or `Cmd+Shift+R` (Mac)
- Or clear cache in DevTools → Application → Clear storage

**5. Check browser console**
- Look for actual error message
- Check Network tab for failed requests
- Verify request headers

### 404 Errors

**1. Check route configuration**
```bash
docker-compose logs apigateway | grep "Route"
```

**2. Verify service name matches**
```bash
# Check Eureka dashboard
curl http://localhost:8761/eureka/apps
```

**3. Test direct service access**
```bash
# Bypass gateway
curl http://localhost:8082/products
```

### Authentication Issues

**1. Check stored credentials**
```javascript
// In browser console
console.log(localStorage.getItem('username'));
console.log(localStorage.getItem('password'));
console.log(localStorage.getItem('token'));
```

**2. Verify auth headers**
```javascript
import { getAuthHeaders } from './src/config/api.config.js';
console.log(getAuthHeaders());
```

**3. Check backend logs**
```bash
docker-compose logs authservice
```

### Service Not Responding

**1. Check service status**
```bash
docker-compose ps
```

**2. Check service logs**
```bash
docker-compose logs [service-name]
```

**3. Restart service**
```bash
docker-compose restart [service-name]
```

## 🔄 Rebuild After Changes

```bash
# Stop all services
docker-compose down

# Rebuild specific services
docker-compose build apigateway authservice productservice

# Start all services
docker-compose up -d

# Check logs
docker-compose logs -f apigateway
```

## ✅ Verification Checklist

After deployment, verify:

- [ ] API Gateway is running on port 8090
- [ ] All services registered in Eureka (http://localhost:8761)
- [ ] Frontend can fetch products without CORS errors
- [ ] Can add products with image URLs
- [ ] Authentication works through gateway
- [ ] All CRUD operations work
- [ ] No CORS errors in browser console

## 📊 Architecture Flow

```
Frontend (localhost:3000)
    ↓
API Gateway (localhost:8090)
    ↓ (CORS handled here)
    ├→ Auth Service (8087)
    ├→ Product Service (8082)
    ├→ Order Service (8083)
    ├→ Cart Service (8084)
    ├→ Category Service (8085)
    ├→ Payment Service (8088)
    └→ Notification Service (8089)
```

## 🎓 Key Concepts

### Why API Gateway?

1. **Single Entry Point**: One URL for all services
2. **CORS Management**: Handle CORS in one place
3. **Load Balancing**: Distribute requests across instances
4. **Security**: Add authentication/authorization
5. **Monitoring**: Track all requests
6. **Rate Limiting**: Prevent abuse

### Why CORS Configuration?

1. **Browser Security**: Browsers block cross-origin requests
2. **Preflight Requests**: OPTIONS requests need proper response
3. **Credentials**: Cookies and auth headers need explicit permission
4. **Headers**: Custom headers need to be allowed

## 📚 Additional Resources

- [Spring Cloud Gateway Docs](https://spring.io/projects/spring-cloud-gateway)
- [CORS Explained](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)
- [API Gateway Pattern](https://microservices.io/patterns/apigateway.html)

## 🆘 Support

For issues:
1. Check `API-GATEWAY-SETUP.md` for detailed configuration
2. Review logs: `docker-compose logs [service]`
3. Verify Eureka: http://localhost:8761
4. Test with curl (see Testing section)
5. Check browser DevTools Network tab

## 🎉 Success!

Your application now has:
- ✅ Proper CORS configuration
- ✅ Centralized API Gateway
- ✅ Image support for products
- ✅ Auth helpers in frontend
- ✅ All services accessible through one URL

**Access your application:**
- Frontend: http://localhost:3000
- API Gateway: http://localhost:8090
- Eureka Dashboard: http://localhost:8761
