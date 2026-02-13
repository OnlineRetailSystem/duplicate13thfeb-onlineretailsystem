# Quick Start After Docker Reinstall

## What Happened
You reinstalled Docker Desktop, which removed all images and containers. You need to rebuild the images.

## What We're Building
Only the ESSENTIAL services to minimize CPU usage:
- ✅ MySQL (Database)
- ✅ Eureka Server (Service Registry)
- ✅ API Gateway (with JWT)
- ✅ Auth Service (with JWT)
- ✅ Product Service
- ✅ Cart Service

**NOT building** (to save CPU):
- ❌ Kafka & Zookeeper
- ❌ Order Service
- ❌ Payment Service
- ❌ Category Service
- ❌ Notification Service

## Step-by-Step Instructions

### Step 1: Verify Docker is Running
1. Open Docker Desktop
2. Wait for it to fully start (green icon in system tray)
3. Verify: Open PowerShell and run:
   ```bash
   docker --version
   ```
   Should show: `Docker version 28.x.x`

### Step 2: Configure Docker Resources (IMPORTANT!)
1. Open Docker Desktop
2. Click Settings (gear icon)
3. Go to "Resources"
4. Set:
   - **CPUs**: 4 (or maximum available)
   - **Memory**: 6 GB (or 8 GB if available)
   - **Swap**: 2 GB
5. Click "Apply & Restart"
6. Wait for Docker to restart

### Step 3: Navigate to Project Directory
```bash
cd "D:\Synechron\Final project\finalProject-master\Ecom-Backend-Final"
```

### Step 4: Run the Rebuild Script
```bash
rebuild-and-start-minimal.cmd
```

This will:
1. Build 5 service images (takes 5-7 minutes)
2. Start services in stages
3. Wait between stages to avoid CPU overload

**Total time**: ~10 minutes

### Step 5: Verify Services are Running

#### Check Docker Containers:
```bash
docker-compose -f docker-compose-optimized.yml ps
```

Expected output: All services should show "Up" or "running"

#### Check Eureka Dashboard:
Open browser: http://localhost:8761

Should show 4-5 services registered:
- APIGATEWAY
- AUTHSERVICE
- PRODUCTSERVICE
- CARTSERVICE

### Step 6: Test JWT Authentication
```bash
test-jwt-minimal.cmd
```

This will:
1. Create a test user
2. Sign in and get JWT token
3. Create an admin user
4. Test product service

## Expected Results

### Successful Build Output:
```
✓ Eureka Server built successfully
✓ API Gateway built successfully
✓ Auth Service built successfully
✓ Product Service built successfully
✓ Cart Service built successfully
```

### Successful Startup:
```
Container Status:
ecom-mysql              Up (healthy)
ecom-eureka-server      Up (healthy)
ecom-authservice        Up
ecom-productservice     Up
ecom-cartservice        Up
ecom-apigateway         Up
```

### Successful JWT Test:
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "username": "testuser",
  "roles": "ROLE_USER",
  "message": "Login successful"
}
```

## Troubleshooting

### Issue: Build fails with "out of memory"
**Solution**:
1. Close all other applications
2. Increase Docker memory to 8GB
3. Try again

### Issue: Build is very slow
**Solution**:
- This is normal for first build
- Each service takes 1-2 minutes to build
- Total: 5-7 minutes for all services

### Issue: Service won't start
**Solution**:
```bash
# Check logs
docker-compose -f docker-compose-optimized.yml logs [service-name]

# Restart specific service
docker-compose -f docker-compose-optimized.yml restart [service-name]
```

### Issue: Docker Desktop crashes during build
**Solution**:
1. Restart Docker Desktop
2. Close other applications
3. Build services one at a time:
   ```bash
   docker-compose -f docker-compose-optimized.yml build eureka-server
   docker-compose -f docker-compose-optimized.yml build apigateway
   docker-compose -f docker-compose-optimized.yml build authservice
   docker-compose -f docker-compose-optimized.yml build productservice
   docker-compose -f docker-compose-optimized.yml build cartservice
   ```

### Issue: Port already in use
**Solution**:
```bash
# Check what's using the port
netstat -ano | findstr :8090

# Kill the process (replace PID with actual process ID)
taskkill /PID [PID] /F
```

## What You Can Test After Setup

### ✅ JWT Authentication
- User signup
- User signin
- Token generation
- Token validation

### ✅ Product Management
- List all products
- Create product (admin only)
- Update product (admin only)
- Delete product (admin only)

### ✅ Cart Operations
- Add to cart
- View cart
- Update cart quantity
- Remove from cart

### ✅ API Gateway
- All requests go through port 8090
- Routing to different services
- CORS configuration

### ✅ Service Discovery
- Services register with Eureka
- API Gateway discovers services
- Health checks

## What You CANNOT Test (Not Built)

### ❌ Kafka Event Streaming
- User registration events
- Order events
- Payment events

### ❌ Order Management
- Create orders
- View orders
- Update order status

### ❌ Payment Processing
- Stripe integration
- Payment events

### ❌ Notifications
- Email notifications
- Event consumption

## Next Steps After Successful Setup

1. **Test JWT thoroughly**:
   ```bash
   test-jwt-minimal.cmd
   ```

2. **Check Eureka Dashboard**:
   - Open http://localhost:8761
   - Verify all services are registered

3. **Test API Gateway routing**:
   ```bash
   # Test auth route
   curl http://localhost:8090/signin
   
   # Test product route
   curl http://localhost:8090/products
   
   # Test cart route
   curl http://localhost:8090/cart/testuser
   ```

4. **Monitor CPU usage**:
   ```bash
   docker stats
   ```
   - Should stay below 80%
   - If higher, services may be restarting

5. **Document what works**:
   - Create a list of tested endpoints
   - Note any issues found
   - Prepare for frontend integration

## Useful Commands

```bash
# View all logs
docker-compose -f docker-compose-optimized.yml logs -f

# View specific service logs
docker-compose -f docker-compose-optimized.yml logs -f authservice

# Restart a service
docker-compose -f docker-compose-optimized.yml restart authservice

# Stop all services
docker-compose -f docker-compose-optimized.yml down

# Start all services
docker-compose -f docker-compose-optimized.yml up -d

# Check service status
docker-compose -f docker-compose-optimized.yml ps

# Monitor resource usage
docker stats
```

## Summary

**Time Required**: ~10 minutes
**Services Built**: 5 essential services
**Services Running**: 6 (including MySQL)
**CPU Usage**: Should be manageable
**What Works**: JWT, Products, Cart, API Gateway
**What Doesn't**: Kafka, Orders, Payments, Notifications

Once this minimal setup is stable and tested, you can gradually add more services if needed.
