# API Gateway Setup Guide

## Overview

All frontend requests now go through the API Gateway on port 8090. This provides:
- Single entry point for all services
- CORS handling
- Load balancing
- Service discovery integration
- Future: JWT authentication, rate limiting, etc.

## Changes Made

### 1. API Gateway Configuration

**File:** `apigateway/src/main/java/com/ecom/apigateway/config/CorsConfig.java`

- Added global CORS configuration
- Allows requests from `http://localhost:3000` (frontend)
- Allows all HTTP methods (GET, POST, PUT, DELETE, PATCH, OPTIONS)
- Allows credentials (cookies, auth headers)
- Max age: 1 hour for preflight requests

**File:** `apigateway/src/main/resources/application.properties`

Added explicit routes for all services:
- `/auth/**`, `/signin`, `/signup`, `/user/**` → Auth Service
- `/products/**` → Product Service
- `/orders/**` → Order Service
- `/cart/**` → Cart Service
- `/categories/**` → Category Service
- `/payments/**` → Payment Service
- `/notifications/**` → Notification Service

### 2. Backend Services CORS

Added `CorsConfig.java` to all services:
- authservice
- productservice
- orderservice
- cartservice
- categoryservice

Each allows requests from:
- `http://localhost:3000` (frontend)
- `http://localhost:5173` (Vite dev server)
- `http://localhost:8090` (API Gateway)

### 3. Frontend Configuration

**Updated Files:**
- `.env.development` - All services point to `http://localhost:8090`
- `.env.production` - All services point to `http://localhost:8090`
- `src/config/api.config.js` - Added JWT/auth helpers

**New Features:**
- `getAuthHeaders()` - Automatically adds JWT or Basic Auth
- `apiCall()` - Wrapper for fetch with auth headers
- Supports both JWT tokens and Basic Auth fallback

### 4. Product Model Enhancement

**File:** `productservice/src/main/java/com/ecom/productservice/models/Product.java`

Added `imageUrl` field:
```java
@Column(length = 1000)
private String imageUrl;
```

## API Endpoints

### Through API Gateway (Port 8090)

| Service | Endpoint | Gateway Route |
|---------|----------|---------------|
| Auth | `/signin`, `/signup` | `http://localhost:8090/signin` |
| Auth | `/user/**` | `http://localhost:8090/user/{username}` |
| Product | `/products/**` | `http://localhost:8090/products` |
| Order | `/orders/**` | `http://localhost:8090/orders` |
| Cart | `/cart/**` | `http://localhost:8090/cart` |
| Category | `/categories/**` | `http://localhost:8090/categories` |
| Payment | `/payments/**` | `http://localhost:8090/payments` |
| Notification | `/notifications/**` | `http://localhost:8090/notifications` |

## Frontend Usage

### Option 1: Using API Config (Recommended)

```javascript
import { PRODUCT_SERVICE_URL, apiCall } from '../config/api.config';

// GET request with auth
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`);
const products = await response.json();

// POST request with auth
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`, {
  method: 'POST',
  body: JSON.stringify(productData)
});
```

### Option 2: Manual Fetch

```javascript
import { getAuthHeaders } from '../config/api.config';

const response = await fetch('http://localhost:8090/products', {
  method: 'GET',
  headers: getAuthHeaders()
});
```

### Option 3: Direct (Not Recommended)

```javascript
const response = await fetch('http://localhost:8090/products', {
  method: 'GET',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ' + localStorage.getItem('token')
  }
});
```

## Authentication Flow

### 1. Login
```javascript
const response = await fetch('http://localhost:8090/signin', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ username, password })
});

const data = await response.json();
// Store token if JWT is implemented
localStorage.setItem('token', data.token);
// Or store credentials for Basic Auth
localStorage.setItem('username', username);
localStorage.setItem('password', password);
```

### 2. Authenticated Requests
```javascript
import { apiCall, PRODUCT_SERVICE_URL } from '../config/api.config';

// Automatically includes auth headers
const response = await apiCall(`${PRODUCT_SERVICE_URL}/products`);
```

## Testing

### 1. Test CORS
```bash
curl -H "Origin: http://localhost:3000" \
     -H "Access-Control-Request-Method: GET" \
     -H "Access-Control-Request-Headers: Content-Type" \
     -X OPTIONS \
     http://localhost:8090/products
```

Expected headers in response:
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

# Add product
curl -X POST http://localhost:8090/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Product","price":99.99,"quantity":10,"category":"Electronics","imageUrl":"https://example.com/image.jpg"}'
```

### 3. Test Auth
```bash
# Register
curl -X POST http://localhost:8090/signup \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123","email":"test@example.com"}'

# Login
curl -X POST http://localhost:8090/signin \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123"}'
```

## Troubleshooting

### CORS Errors Still Appearing

1. **Check API Gateway is running**
   ```bash
   curl http://localhost:8090/actuator/health
   ```

2. **Verify service registration**
   - Open http://localhost:8761
   - Check all services are registered

3. **Check frontend is using correct URL**
   ```javascript
   console.log(import.meta.env.VITE_PRODUCT_SERVICE_URL);
   // Should be: http://localhost:8090
   ```

4. **Clear browser cache**
   - Hard refresh: Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)
   - Or clear cache in DevTools

### 404 Errors

1. **Check route configuration**
   ```bash
   # View API Gateway logs
   docker-compose logs apigateway
   ```

2. **Verify service is registered**
   - Check Eureka dashboard: http://localhost:8761
   - Service name should match route configuration

3. **Test direct service access**
   ```bash
   # Bypass gateway to test service directly
   curl http://localhost:8082/products
   ```

### Authentication Issues

1. **Check token storage**
   ```javascript
   console.log(localStorage.getItem('token'));
   console.log(localStorage.getItem('username'));
   ```

2. **Verify auth headers**
   ```javascript
   import { getAuthHeaders } from '../config/api.config';
   console.log(getAuthHeaders());
   ```

3. **Check backend logs**
   ```bash
   docker-compose logs authservice
   ```

## Rebuild After Changes

```bash
# Stop services
docker-compose down

# Rebuild affected services
docker-compose build apigateway authservice productservice orderservice cartservice categoryservice

# Start services
docker-compose up -d

# Check logs
docker-compose logs -f apigateway
```

## Next Steps

### Implement JWT Authentication

1. Add JWT library to Auth Service
2. Generate JWT token on login
3. Add JWT filter to API Gateway
4. Validate tokens in gateway
5. Update frontend to use JWT

### Add Rate Limiting

```properties
# In application.properties
spring.cloud.gateway.routes[0].filters[0]=RequestRateLimiter
```

### Add Request Logging

```java
@Bean
public GlobalFilter customGlobalFilter() {
    return (exchange, chain) -> {
        log.info("Request: {} {}", 
            exchange.getRequest().getMethod(),
            exchange.getRequest().getURI());
        return chain.filter(exchange);
    };
}
```

## Support

For issues:
1. Check API Gateway logs: `docker-compose logs apigateway`
2. Check service logs: `docker-compose logs [service-name]`
3. Verify Eureka registration: http://localhost:8761
4. Test CORS with curl (see Testing section)
5. Check browser DevTools Network tab
