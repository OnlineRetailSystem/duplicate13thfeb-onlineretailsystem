# Backend Testing Guide

## Overview
This guide focuses on testing the backend services completely before touching the frontend.

## Prerequisites
1. Docker Desktop installed and running
2. Ports available: 3307, 8761, 8090, 8087, 8082-8089, 9092, 2181
3. At least 8GB RAM allocated to Docker

## Phase 1: Validation

### Step 1: Validate Environment
```bash
cd Ecom-Backend-Final
validate-backend.cmd
```

This checks:
- Docker installation
- Required Dockerfiles
- Required pom.xml files
- Port availability

## Phase 2: Build and Start

### Step 2: Build and Start Backend Services
```bash
test-backend.cmd
```

This will:
1. Stop any existing containers
2. Build all services (takes 5-10 minutes)
3. Start all containers
4. Wait 60 seconds for startup
5. Show service status

### Step 3: Verify Services are Running
```bash
docker-compose ps
```

Expected output: All services should show "Up" or "healthy" status

### Step 4: Check Eureka Dashboard
Open browser: http://localhost:8761

You should see all services registered:
- APIGATEWAY
- AUTHSERVICE
- PRODUCTSERVICE
- ORDERSERVICE
- CARTSERVICE
- CATEGORYSERVICE
- NOTIFICATIONSERVICE

## Phase 3: Infrastructure Testing

### Test 1: MySQL Connection
```bash
docker exec -it ecom-mysql mysql -uroot -proot -e "SHOW DATABASES;"
```

Expected databases:
- authservice
- productdb
- orderdb
- cartdb
- categorydb
- notificationdb

### Test 2: Kafka Topics
```bash
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
```

Expected topics (may be created on first use):
- user-events
- order-events
- payment-events

### Test 3: Zookeeper
```bash
docker exec ecom-zookeeper bash -c "echo ruok | nc localhost 2181"
```

Expected output: `imok`

## Phase 4: JWT Authentication Testing

### Test 1: Create Test User
```bash
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\",\"email\":\"test@example.com\",\"roles\":\"ROLE_USER\"}"
```

Expected: `"User registered successfully"`

### Test 2: Sign In and Get JWT Token
```bash
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"testuser\",\"password\":\"test123\"}"
```

Expected response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "username": "testuser",
  "roles": "ROLE_USER",
  "message": "Login successful"
}
```

### Test 3: Use JWT Token for Protected Endpoint
```bash
# Replace YOUR_TOKEN with the token from Test 2
curl -X GET http://localhost:8090/user/testuser -H "Authorization: Bearer YOUR_TOKEN"
```

Expected: User details without password

### Test 4: Create Admin User
```bash
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\",\"email\":\"admin@example.com\",\"roles\":\"ROLE_ADMIN\"}"
```

### Test 5: Admin Sign In
```bash
curl -X POST http://localhost:8090/signin -H "Content-Type: application/json" -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
```

Expected: JWT token with ROLE_ADMIN

### Automated JWT Testing
```bash
test-jwt.cmd
```

## Phase 5: Kafka Integration Testing

### Test 1: Check Kafka is Running
```bash
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
```

### Test 2: Create User (Triggers Kafka Event)
```bash
curl -X POST http://localhost:8090/signup -H "Content-Type: application/json" -d "{\"username\":\"kafkatest\",\"password\":\"test123\",\"email\":\"kafka@example.com\",\"roles\":\"ROLE_USER\"}"
```

### Test 3: Check Auth Service Logs for Producer
```bash
docker-compose logs authservice | findstr "Published"
```

Expected: `Published USER_REGISTERED event`

### Test 4: Check Notification Service Logs for Consumer
```bash
docker-compose logs notificationservice | findstr "Received"
```

Expected: Messages showing event consumption

### Test 5: Monitor Kafka Messages in Real-Time
```bash
docker exec ecom-kafka kafka-console-consumer --bootstrap-server localhost:9092 --topic user-events --from-beginning
```

Then in another terminal, create a new user and watch the message appear.

### Automated Kafka Testing
```bash
test-kafka.cmd
```

## Phase 6: Service-Specific Testing

### Product Service
```bash
# Get all products
curl http://localhost:8090/products

# Create a product (requires admin token)
curl -X POST http://localhost:8090/products -H "Content-Type: application/json" -H "Authorization: Bearer ADMIN_TOKEN" -d "{\"name\":\"Test Product\",\"price\":99.99,\"quantity\":10,\"category\":\"Electronics\"}"
```

### Cart Service
```bash
# Add to cart (requires user token)
curl -X POST http://localhost:8090/cart/add -H "Content-Type: application/json" -H "Authorization: Bearer USER_TOKEN" -d "{\"username\":\"testuser\",\"productId\":1,\"quantity\":2}"

# Get cart
curl http://localhost:8090/cart/testuser
```

### Order Service
```bash
# Get all orders
curl http://localhost:8090/orders

# Create order (requires user token)
curl -X POST http://localhost:8090/orders -H "Content-Type: application/json" -H "Authorization: Bearer USER_TOKEN" -d "{\"username\":\"testuser\",\"productId\":1,\"quantity\":1,\"totalPrice\":99.99}"
```

## Phase 7: Troubleshooting

### Check Service Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f authservice
docker-compose logs -f apigateway
docker-compose logs -f productservice
```

### Common Issues

#### Issue 1: Service Won't Start
```bash
# Check logs
docker-compose logs [service-name]

# Restart specific service
docker-compose restart [service-name]
```

#### Issue 2: MySQL Connection Failed
```bash
# Check MySQL is running
docker exec -it ecom-mysql mysql -uroot -proot

# Check databases exist
docker exec -it ecom-mysql mysql -uroot -proot -e "SHOW DATABASES;"
```

#### Issue 3: Eureka Registration Failed
```bash
# Check Eureka logs
docker-compose logs eureka-server

# Verify network
docker network inspect ecom-backend-final_ecom-network
```

#### Issue 4: Kafka Connection Failed
```bash
# Check Kafka logs
docker-compose logs kafka

# Check Zookeeper
docker-compose logs zookeeper

# Verify Kafka is accessible
docker exec ecom-kafka kafka-broker-api-versions --bootstrap-server localhost:9092
```

### Restart Everything
```bash
docker-compose down
docker-compose up -d
```

### Clean Restart (removes volumes)
```bash
docker-compose down -v
docker-compose up -d
```

## Phase 8: Health Checks

### Service Health Endpoints
```bash
# Eureka
curl http://localhost:8761/actuator/health

# Auth Service
curl http://localhost:8087/actuator/health

# Product Service
curl http://localhost:8082/actuator/health
```

### Database Health
```bash
docker exec ecom-mysql mysqladmin ping -h localhost -uroot -proot
```

### Kafka Health
```bash
docker exec ecom-kafka kafka-broker-api-versions --bootstrap-server localhost:9092
```

## Success Criteria

Backend is ready when:
- ✅ All containers are running (docker-compose ps shows "Up")
- ✅ All services registered in Eureka (http://localhost:8761)
- ✅ MySQL databases created and accessible
- ✅ Kafka topics created and accessible
- ✅ JWT authentication works (signup, signin, token validation)
- ✅ Kafka events are published and consumed
- ✅ API Gateway routes requests correctly
- ✅ CORS is configured properly
- ✅ All service logs show no errors

## Next Steps

Once all backend tests pass:
1. Document any issues found and fixed
2. Create a backend health report
3. Proceed to frontend integration testing
4. Test end-to-end flows

## Quick Reference

### Service Ports
- MySQL: 3307
- Zookeeper: 2181
- Kafka: 9092, 29092
- Eureka: 8761
- API Gateway: 8090
- Auth Service: 8087
- Product Service: 8082
- Order Service: 8083
- Cart Service: 8084
- Category Service: 8085
- Payment Service: 8088
- Notification Service: 8089

### Useful Commands
```bash
# View all logs
docker-compose logs -f

# View specific service
docker-compose logs -f [service-name]

# Restart service
docker-compose restart [service-name]

# Stop all
docker-compose down

# Start all
docker-compose up -d

# Rebuild and start
docker-compose up -d --build

# Check status
docker-compose ps

# Execute command in container
docker exec -it [container-name] [command]
```
