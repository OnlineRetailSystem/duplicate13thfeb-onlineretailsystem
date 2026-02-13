# System Stabilization Plan - Complete Implementation Guide

## Overview
This document tracks the complete stabilization and enhancement of the E-commerce microservices system.

---

## PHASE 1: Backend Stabilization ✓ (IN PROGRESS)

### 1.1 Docker Setup Issues Identified

#### Current Issues:
1. **Kafka Health Check Failing** - Causing cascade failures
2. **Service Startup Order** - All services try to start simultaneously
3. **Resource Constraints** - CPU exhaustion on low-end systems
4. **Missing Health Checks** - Some services lack proper health checks

#### Solutions Implemented:
- ✅ Created `docker-compose-optimized.yml` with resource limits
- ✅ Created staged startup script (`start-backend-staged.cmd`)
- ✅ Created minimal setup (`start-minimal.cmd`) for low-resource systems
- ✅ Added proper health checks with longer timeouts

### 1.2 Service Dependencies Fixed

```
Startup Order:
1. MySQL (30s wait)
2. Zookeeper (30s wait)
3. Kafka (30s wait)
4. Eureka Server (40s wait)
5. Auth Service (30s wait)
6. Product, Cart Services (30s wait)
7. Order, Category Services (20s wait)
8. Payment, Notification Services (20s wait)
9. API Gateway (20s wait)
```

### 1.3 Database Connectivity

#### Databases Created:
- `authservice` - User authentication data
- `productdb` - Product inventory
- `orderdb` - Order management
- `cartdb` - Shopping cart data
- `categorydb` - Product categories
- `notificationdb` - Notification logs

#### Connection String Format:
```
jdbc:mysql://mysql:3306/{database}?useSSL=false&serverTimezone=UTC&createDatabaseIfNotExist=true
```

### 1.4 Network Configuration
- Network: `ecom-network` (bridge driver)
- All services on same network
- Internal DNS resolution enabled

---

## PHASE 2: Security & Kafka Testing (NEXT)

### 2.1 JWT Implementation Status

#### Completed:
- ✅ JWT dependencies added to Auth Service
- ✅ JWT dependencies added to API Gateway
- ✅ JwtUtil class created in Auth Service
- ✅ JwtUtil class created in API Gateway (with matching secret)
- ✅ AuthController updated to return JWT tokens
- ✅ JWT configuration in application.properties

#### JWT Secret Configuration:
```properties
jwt.secret=mySecretKeyForEcommerceApplication2024
jwt.expiration=86400000  # 24 hours
```

#### To Test:
```bash
# 1. Create user
curl -X POST http://localhost:8090/signup \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123","email":"test@test.com","roles":"ROLE_USER"}'

# 2. Sign in (get token)
curl -X POST http://localhost:8090/signin \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}'

# 3. Use token
curl -X GET http://localhost:8090/user/testuser \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 2.2 Kafka Testing Plan

#### Current Kafka Configuration:
- **Bootstrap Server**: `kafka:9092`
- **Topics**: Auto-create enabled
- **Partitions**: 3 per topic
- **Replication Factor**: 1

#### Services with Kafka:
1. **Auth Service** - Producer (user events)
2. **Product Service** - Producer (product events)
3. **Order Service** - Producer & Consumer (order events)
4. **Payment Service** - Producer & Consumer (payment events)
5. **Notification Service** - Consumer (all events)

#### Kafka Topics to Create:
```
user-events          # User registration, login
product-events       # Product CRUD operations
order-events         # Order placement, updates
payment-events       # Payment success/failure
inventory-events     # Stock updates, low stock alerts
shipping-events      # Shipping status updates
```

#### Test Commands:
```bash
# List topics
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list

# Create topic manually
docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 \
  --create --topic user-events --partitions 3 --replication-factor 1

# Consume messages
docker exec ecom-kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 --topic user-events --from-beginning
```

---

## PHASE 3: Kafka Event Flow Implementation (PLANNED)

### 3.1 Event Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     KAFKA EVENT BUS                          │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  user-events:                                                │
│    ├─ USER_REGISTERED (Auth → Notification)                 │
│    └─ USER_LOGGED_IN (Auth → Notification)                  │
│                                                               │
│  product-events:                                             │
│    ├─ PRODUCT_CREATED (Product → Notification)              │
│    ├─ PRODUCT_UPDATED (Product → Notification)              │
│    ├─ PRODUCT_DELETED (Product → Notification)              │
│    └─ LOW_STOCK_ALERT (Product → Notification)              │
│                                                               │
│  order-events:                                               │
│    ├─ ORDER_PLACED (Order → Payment, Notification)          │
│    ├─ ORDER_CONFIRMED (Order → Product, Notification)       │
│    └─ ORDER_CANCELLED (Order → Product, Notification)       │
│                                                               │
│  payment-events:                                             │
│    ├─ PAYMENT_SUCCESS (Payment → Order, Notification)       │
│    └─ PAYMENT_FAILED (Payment → Order, Notification)        │
│                                                               │
│  inventory-events:                                           │
│    ├─ STOCK_REDUCED (Product → Notification)                │
│    └─ RESTOCK_NEEDED (Product → Notification)               │
│                                                               │
│  shipping-events:                                            │
│    ├─ SHIPPED (Order → Notification)                        │
│    ├─ OUT_FOR_DELIVERY (Order → Notification)               │
│    └─ DELIVERED (Order → Notification)                      │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 Service-by-Service Kafka Implementation

#### Auth Service (Producer)
**Events Published:**
- `USER_REGISTERED` → user-events
- `USER_LOGGED_IN` → user-events

**Implementation:**
```java
// Already implemented in:
// com.ecom.authservice.kafka.AuthEventProducer
```

#### Product Service (Producer)
**Events to Add:**
- `PRODUCT_CREATED` → product-events
- `PRODUCT_UPDATED` → product-events
- `PRODUCT_DELETED` → product-events
- `LOW_STOCK_ALERT` → inventory-events

**Files to Create:**
- `ProductEventProducer.java`
- `InventoryEventProducer.java`

#### Order Service (Producer & Consumer)
**Events Published:**
- `ORDER_PLACED` → order-events
- `ORDER_CONFIRMED` → order-events
- `ORDER_CANCELLED` → order-events
- `SHIPPING_STATUS_UPDATED` → shipping-events

**Events Consumed:**
- `PAYMENT_SUCCESS` from payment-events
- `PAYMENT_FAILED` from payment-events

**Files to Create:**
- `OrderEventProducer.java`
- `PaymentEventConsumer.java`

#### Payment Service (Producer & Consumer)
**Events Published:**
- `PAYMENT_SUCCESS` → payment-events
- `PAYMENT_FAILED` → payment-events

**Events Consumed:**
- `ORDER_PLACED` from order-events

**Files to Update:**
- `PaymentEventProducer.java` (already exists)
- `OrderEventConsumer.java` (to create)

#### Notification Service (Consumer Only)
**Events Consumed:**
- ALL events from all topics

**Notifications to Send:**
1. User registered → Welcome email
2. User logged in → Login notification
3. Order placed → Order confirmation
4. Payment success → Payment receipt
5. Shipping update → Tracking notification
6. Low stock → Admin alert
7. Product created → Admin notification

**Files to Create:**
- `UserEventConsumer.java`
- `ProductEventConsumer.java`
- `OrderEventConsumer.java`
- `PaymentEventConsumer.java`
- `InventoryEventConsumer.java`
- `ShippingEventConsumer.java`
- `EmailService.java`
- `SMSService.java`

---

## PHASE 4: Inventory Service Enhancement (PLANNED)

### 4.1 Stock Management Features

#### Features to Add:
1. **Track Stock Levels**
   - Current quantity
   - Reserved quantity (in carts)
   - Available quantity

2. **Reduce Stock on Order**
   - Listen to ORDER_CONFIRMED event
   - Reduce available stock
   - Publish STOCK_REDUCED event

3. **Low Stock Detection**
   - Check threshold (e.g., < 10 units)
   - Publish LOW_STOCK_ALERT event
   - Trigger admin notification

4. **Restock Management**
   - Admin can update stock
   - Publish STOCK_UPDATED event

#### Files to Create/Update:
```
productservice/
├── models/
│   └── Inventory.java (new)
├── repositories/
│   └── InventoryRepository.java (new)
├── services/
│   ├── InventoryService.java (new)
│   └── ProductService.java (update)
├── kafka/
│   ├── OrderEventConsumer.java (new)
│   └── InventoryEventProducer.java (new)
└── controllers/
    └── InventoryController.java (new)
```

---

## PHASE 5: Notification Service Implementation (PLANNED)

### 5.1 Notification Types

#### Email Notifications:
- Welcome email (user registration)
- Order confirmation
- Payment receipt
- Shipping updates
- Low stock alerts (admin)

#### SMS Notifications (Optional):
- Order placed
- Out for delivery
- Delivered

#### In-App Notifications:
- All events stored in database
- User can view notification history

### 5.2 Implementation Plan

#### Database Schema:
```sql
CREATE TABLE notifications (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id VARCHAR(255),
    type VARCHAR(50),
    title VARCHAR(255),
    message TEXT,
    read_status BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### Files to Create:
```
notificationservice/
├── models/
│   ├── Notification.java
│   └── NotificationType.java (enum)
├── repositories/
│   └── NotificationRepository.java
├── services/
│   ├── NotificationService.java
│   ├── EmailService.java
│   └── SMSService.java
├── kafka/
│   ├── UserEventConsumer.java
│   ├── OrderEventConsumer.java
│   ├── PaymentEventConsumer.java
│   ├── ProductEventConsumer.java
│   └── ShippingEventConsumer.java
└── controllers/
    └── NotificationController.java
```

---

## PHASE 6: Product Service Enhancements (PLANNED)

### 6.1 Admin Product Management

#### Features to Add:
1. **Create Product**
   - Add product details
   - Upload images
   - Set initial stock
   - Publish PRODUCT_CREATED event

2. **Update Product**
   - Edit details
   - Update images
   - Adjust pricing
   - Publish PRODUCT_UPDATED event

3. **Delete Product**
   - Soft delete (mark as inactive)
   - Publish PRODUCT_DELETED event

4. **Image Upload**
   - Store images in file system or cloud
   - Return image URLs

#### API Endpoints:
```
POST   /products              - Create product (ADMIN)
PUT    /products/{id}         - Update product (ADMIN)
DELETE /products/{id}         - Delete product (ADMIN)
POST   /products/{id}/images  - Upload image (ADMIN)
GET    /products              - List products (PUBLIC)
GET    /products/{id}         - Get product (PUBLIC)
```

#### Files to Update:
```
productservice/
├── controllers/
│   └── ProductController.java (add CRUD operations)
├── services/
│   ├── ProductService.java (add business logic)
│   └── ImageService.java (new - handle uploads)
└── kafka/
    └── ProductEventProducer.java (new)
```

---

## PHASE 7: Shipping Management (PLANNED)

### 7.1 Shipping Status Workflow

#### Status Flow:
```
PENDING → CONFIRMED → PROCESSING → SHIPPED → OUT_FOR_DELIVERY → DELIVERED
                                  ↓
                              CANCELLED
```

#### Features:
1. **Admin Updates Status**
   - Change order status
   - Add tracking number
   - Publish SHIPPING_STATUS_UPDATED event

2. **User Tracking**
   - View current status
   - See status history
   - Receive notifications on updates

#### Files to Update:
```
orderservice/
├── models/
│   ├── Order.java (add shipping fields)
│   └── ShippingStatus.java (enum)
├── services/
│   └── OrderService.java (add status update logic)
├── kafka/
│   └── ShippingEventProducer.java (new)
└── controllers/
    └── OrderController.java (add status endpoints)
```

---

## PHASE 8: Frontend Alignment (PLANNED)

### 8.1 Changes Required

#### Authentication:
- ✅ JWT token storage implemented
- ✅ API calls use Authorization header
- ✅ Modern SignIn UI created
- ⏳ SignUp UI to update
- ⏳ Protected routes implementation

#### Product Management:
- ⏳ Admin product CRUD UI
- ⏳ Image upload component
- ⏳ Stock management UI

#### Order Management:
- ⏳ Order placement flow
- ⏳ Order history with status
- ⏳ Shipping tracking UI

#### Notifications:
- ⏳ Notification bell icon
- ⏳ Notification dropdown
- ⏳ Notification history page
- ⏳ Real-time updates (WebSocket or polling)

### 8.2 API Integration Points

```javascript
// Auth
POST /signup
POST /signin
GET  /user/{username}

// Products
GET    /products
GET    /products/{id}
POST   /products (ADMIN)
PUT    /products/{id} (ADMIN)
DELETE /products/{id} (ADMIN)

// Cart
GET    /cart/{username}
POST   /cart/add
PUT    /cart/{id}
DELETE /cart/{id}

// Orders
GET    /orders
POST   /orders
PUT    /orders/{id}/status (ADMIN)

// Notifications
GET    /notifications/{username}
PUT    /notifications/{id}/read
```

---

## PHASE 9: Final Verification (PLANNED)

### 9.1 Testing Checklist

#### Docker:
- [ ] All containers start successfully
- [ ] No containers restarting
- [ ] Health checks passing
- [ ] Network connectivity working
- [ ] Volumes persisting data

#### JWT:
- [ ] User can sign up
- [ ] User can sign in
- [ ] JWT token generated
- [ ] Token stored in localStorage
- [ ] Protected endpoints require token
- [ ] Role-based access working (ADMIN vs USER)
- [ ] Token expiration handled

#### Kafka:
- [ ] All topics created
- [ ] Producers publishing events
- [ ] Consumers receiving events
- [ ] No message loss
- [ ] Event ordering maintained
- [ ] Error handling working

#### Services:
- [ ] Auth Service: User management working
- [ ] Product Service: CRUD operations working
- [ ] Order Service: Order placement working
- [ ] Payment Service: Payment processing working
- [ ] Cart Service: Cart operations working
- [ ] Notification Service: Notifications sent
- [ ] API Gateway: Routing working

#### Event Flows:
- [ ] User signup → Welcome notification
- [ ] Order placed → Payment → Confirmation
- [ ] Payment success → Order confirmed → Stock reduced
- [ ] Low stock → Admin notified
- [ ] Shipping update → User notified

#### Frontend:
- [ ] Can sign in/up
- [ ] Can browse products
- [ ] Can add to cart
- [ ] Can place order
- [ ] Can view order history
- [ ] Can see notifications
- [ ] Admin can manage products
- [ ] Admin can update shipping status

### 9.2 Documentation Deliverables

#### 1. Kafka Implementation Map
```
Service          | Role              | Topics                    | Events
-----------------|-------------------|---------------------------|------------------
Auth Service     | Producer          | user-events               | USER_REGISTERED, USER_LOGGED_IN
Product Service  | Producer          | product-events            | PRODUCT_CREATED, PRODUCT_UPDATED, PRODUCT_DELETED
                 |                   | inventory-events          | LOW_STOCK_ALERT, STOCK_REDUCED
Order Service    | Producer/Consumer | order-events              | ORDER_PLACED, ORDER_CONFIRMED
                 |                   | shipping-events           | SHIPPING_STATUS_UPDATED
Payment Service  | Producer/Consumer | payment-events            | PAYMENT_SUCCESS, PAYMENT_FAILED
Notification     | Consumer          | ALL topics                | Sends notifications for all events
```

#### 2. Event Flow Diagram
(To be created as visual diagram)

#### 3. Backend Changes Summary
(To be documented after implementation)

#### 4. Frontend Changes Summary
(To be documented after implementation)

---

## Current Status

### ✅ Completed:
- Docker setup optimized
- JWT implementation in Auth Service
- JWT implementation in API Gateway
- Modern frontend UI design system
- Modern SignIn component
- API configuration centralized
- Resource-optimized docker-compose

### 🔄 In Progress:
- Backend stabilization
- Docker testing

### ⏳ Pending:
- Kafka event flow implementation
- Inventory management
- Notification service
- Product management enhancements
- Shipping management
- Frontend alignment
- Complete system testing

---

## Next Immediate Steps

1. **Test Current Docker Setup**
   ```bash
   cd Ecom-Backend-Final
   rebuild-and-start-minimal.cmd
   ```

2. **Verify Services Running**
   ```bash
   docker-compose -f docker-compose-optimized.yml ps
   ```

3. **Test JWT Authentication**
   ```bash
   test-jwt-minimal.cmd
   ```

4. **Check Kafka Topics**
   ```bash
   docker exec ecom-kafka kafka-topics --bootstrap-server localhost:9092 --list
   ```

5. **Proceed to Phase 3** (Kafka Implementation)

---

## Timeline Estimate

- Phase 1: Backend Stabilization - 2-3 hours
- Phase 2: Security & Kafka Testing - 1-2 hours
- Phase 3: Kafka Event Flow - 4-6 hours
- Phase 4: Inventory Enhancement - 2-3 hours
- Phase 5: Notification Service - 3-4 hours
- Phase 6: Product Enhancements - 2-3 hours
- Phase 7: Shipping Management - 2-3 hours
- Phase 8: Frontend Alignment - 4-6 hours
- Phase 9: Final Verification - 2-3 hours

**Total Estimated Time: 22-33 hours**

---

## Success Criteria

System is considered stable when:
- ✅ All Docker containers running without restarts
- ✅ JWT authentication working end-to-end
- ✅ Kafka events flowing through all services
- ✅ Notifications triggered by events
- ✅ Inventory tracking active
- ✅ Product management complete
- ✅ Shipping status updates working
- ✅ Frontend integrated with all backend changes
- ✅ No errors in logs
- ✅ All tests passing
