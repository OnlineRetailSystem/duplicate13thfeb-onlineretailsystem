# Low Resource System Setup Guide

## Problem
Docker is consuming too much CPU and crashing when starting all services simultaneously.

## Solution
Start services in stages and use resource limits to prevent CPU exhaustion.

## Prerequisites

### 1. Increase Docker Resources
1. Open Docker Desktop
2. Go to Settings → Resources
3. Set:
   - **CPUs**: At least 4 (if available)
   - **Memory**: At least 6GB (8GB recommended)
   - **Swap**: 2GB
   - **Disk**: 20GB
4. Click "Apply & Restart"

### 2. Close Unnecessary Applications
- Close browsers (except one tab for testing)
- Close IDEs except the one you're using
- Close any other heavy applications

## Option 1: Minimal Setup (Recommended for Low CPU)

This starts only the ESSENTIAL services without Kafka:

```bash
cd Ecom-Backend-Final
start-minimal.cmd
```

### Services Started:
- ✅ MySQL (Database)
- ✅ Eureka (Service Registry)
- ✅ API Gateway
- ✅ Auth Service (JWT enabled)
- ✅ Product Service
- ✅ Cart Service

### Services NOT Started (to save CPU):
- ❌ Kafka & Zookeeper
- ❌ Order Service
- ❌ Payment Service
- ❌ Category Service
- ❌ Notification Service

### What You Can Test:
- ✅ User signup/signin with JWT
- ✅ Product listing
- ✅ Add to cart
- ✅ View cart
- ✅ API Gateway routing
- ✅ Eureka service discovery

### What You CANNOT Test:
- ❌ Kafka event streaming
- ❌ Order placement
- ❌ Payment processing
- ❌ Email notifications

## Option 2: Staged Startup (For Medium CPU)

This starts ALL services but in stages to reduce CPU spikes:

```bash
cd Ecom-Backend-Final
start-backend-staged.cmd
```

### Startup Sequence:
1. **Stage 1**: MySQL, Zookeeper (wait 30s)
2. **Stage 2**: Kafka (wait 30s)
3. **Stage 3**: Eureka (wait 30s)
4. **Stage 4**: Auth, Product, Cart (wait 30s)
5. **Stage 5**: Order, Category (wait 20s)
6. **Stage 6**: Payment, Notification (wait 20s)
7. **Stage 7**: API Gateway (wait 20s)

**Total Time**: ~3 minutes

## Option 3: Optimized with Resource Limits

Uses docker-compose-optimized.yml with CPU and memory limits:

```bash
cd Ecom-Backend-Final
docker-compose -f docker-compose-optimized.yml up -d
```

### Resource Limits Per Service:
- MySQL: 0.5 CPU, 512MB RAM
- Kafka: 0.5 CPU, 512MB RAM
- Each Microservice: 0.3-0.5 CPU, 384-512MB RAM

## Monitoring CPU Usage

### Check Docker Stats:
```bash
docker stats
```

This shows real-time CPU and memory usage for each container.

### Check Windows Task Manager:
- Press `Ctrl + Shift + Esc`
- Go to "Performance" tab
- Monitor CPU and Memory usage

## If Docker Still Crashes

### Solution 1: Start Services Manually One by One
```bash
cd Ecom-Backend-Final

# Stop everything
docker-compose down

# Start infrastructure
docker-compose up -d mysql
timeout /t 30

docker-compose up -d eureka-server
timeout /t 40

# Start one service at a time
docker-compose up -d authservice
timeout /t 30

docker-compose up -d productservice
timeout /t 30

docker-compose up -d apigateway
timeout /t 20
```

### Solution 2: Skip Kafka Entirely
Edit `docker-compose.yml` and comment out:
- zookeeper
- kafka
- Any service that depends on kafka

Then start normally.

### Solution 3: Use Minimal Setup + Add Services Later
```bash
# Start minimal
start-minimal.cmd

# Wait for everything to stabilize (2-3 minutes)

# Add Order Service
docker-compose -f docker-compose-optimized.yml up -d orderservice

# Wait 30 seconds

# Add Category Service
docker-compose -f docker-compose-optimized.yml up -d categoryservice
```

## Testing Without Full Stack

### Test JWT Authentication (Minimal Setup):
```bash
# Create user
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"test\",\"password\":\"test123\",\"email\":\"test@test.com\",\"roles\":\"ROLE_USER\"}"

# Sign in (get JWT token)
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"test\",\"password\":\"test123\"}"

# Use token (replace YOUR_TOKEN)
curl -X GET http://localhost:8090/user/test -H "Authorization: Bearer YOUR_TOKEN"
```

### Test Product Service:
```bash
# Get all products
curl http://localhost:8090/products

# Create product (with admin token)
curl -X POST http://localhost:8090/products -H "Content-Type: application/json" -H "Authorization: Bearer ADMIN_TOKEN" -d "{\"name\":\"Test\",\"price\":99,\"quantity\":10,\"category\":\"Test\"}"
```

### Test Cart Service:
```bash
# Add to cart
curl -X POST http://localhost:8090/cart/add -H "Content-Type: application/json" -d "{\"username\":\"test\",\"productId\":1,\"quantity\":2\"}"

# Get cart
curl http://localhost:8090/cart/test
```

## Troubleshooting

### Issue: Docker Desktop keeps crashing
**Solution**: 
1. Restart Docker Desktop
2. Use minimal setup
3. Increase Docker resources
4. Close other applications

### Issue: Services won't start
**Solution**:
```bash
# Check logs
docker-compose logs [service-name]

# Restart specific service
docker-compose restart [service-name]

# Check if port is in use
netstat -ano | findstr :[PORT]
```

### Issue: Out of memory
**Solution**:
1. Increase Docker memory allocation
2. Use minimal setup
3. Start fewer services

### Issue: Kafka won't start
**Solution**:
- Skip Kafka for now (use minimal setup)
- Kafka is only needed for event streaming
- Core functionality works without it

## Recommended Approach for Low-End Systems

1. **Start with Minimal Setup**
   ```bash
   start-minimal.cmd
   ```

2. **Test Core Functionality**
   - JWT authentication
   - Product CRUD
   - Cart operations

3. **Add Services Gradually** (if CPU allows)
   ```bash
   docker-compose -f docker-compose-optimized.yml up -d orderservice
   # Wait and monitor CPU
   
   docker-compose -f docker-compose-optimized.yml up -d categoryservice
   # Wait and monitor CPU
   ```

4. **Skip Kafka** (unless specifically testing event streaming)
   - Kafka is resource-intensive
   - Not required for basic CRUD operations
   - Can be added later when needed

## Success Criteria (Minimal Setup)

Backend is working when:
- ✅ Eureka shows 4-5 services registered
- ✅ Can signup/signin and get JWT token
- ✅ Can list products via API Gateway
- ✅ Can add items to cart
- ✅ Docker CPU usage stays below 80%
- ✅ No services are restarting

## Next Steps

Once minimal setup is stable:
1. Test JWT authentication thoroughly
2. Test API Gateway routing
3. Verify database connections
4. Document what works
5. Gradually add more services if CPU allows
6. Test frontend integration with minimal backend

## Quick Commands Reference

```bash
# Start minimal (recommended)
start-minimal.cmd

# Check status
docker-compose -f docker-compose-optimized.yml ps

# View logs
docker-compose -f docker-compose-optimized.yml logs -f [service]

# Stop all
docker-compose -f docker-compose-optimized.yml down

# Monitor resources
docker stats

# Add a service
docker-compose -f docker-compose-optimized.yml up -d [service-name]

# Restart a service
docker-compose -f docker-compose-optimized.yml restart [service-name]
```
