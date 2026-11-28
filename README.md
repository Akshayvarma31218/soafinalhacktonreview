# DriveEase Fleet Lifecycle & Rental Asset Management Platform

![DriveEase Banner](https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80)

> **Enterprise-grade Commercial Fleet Telematics, Vehicle State Tracking, and Conflict-Free Rental Lifecycle Management Platform** built with **Spring Boot 3 Microservices**, **Spring Cloud (Eureka & API Gateway)**, **OpenFeign**, **PostgreSQL**, and a modern **React + Vite** single-page application.

---

## 1. Project Overview & Business Use Case

**DriveEase** operates a commercial vehicle fleet offering diverse vehicle asset classes (Sedans, Luxury SUVs, Passenger Vans, Commercial Utility Trucks, and Adventure Bikes) for corporate leasing and retail customer rentals.

### Core Capabilities
* **Customer Authentication & Profiles**: Secure sign up and sign in using stateless **JSON Web Tokens (JJWT)** with role-based access control (`USER` vs `ADMIN`). Passwords are encrypted using **BCrypt**.
* **Fleet Catalog & Real-Time Availability**: Browse and filter vehicles by classification (`CAR`, `SUV`, `VAN`, `TRUCK`, `BIKE`) and state (`AVAILABLE`, `RESERVED`, `RENTED`, `MAINTENANCE`).
* **Zero-Overlap Booking Engine**: Mathematical reservation overlap prevention preventing dual bookings for the same vehicle over intersecting date ranges.
* **Automated Lifecycle Transitions**: Inter-service communication via **OpenFeign** automatically switches vehicle status to `RESERVED` upon booking and restores it to `AVAILABLE` upon return.
* **Self-Service Customer Portal**: View personal bookings, cancel upcoming reservations, and process vehicle returns with instant receipt generation.
* **Administrative Fleet Command Center**: Add, update, delete vehicles, inspect global bookings, force status updates, and monitor fleet revenue KPIs.

---

## 2. Microservices Architecture

```
                                  +------------------------------------+
                                  |     React + Vite Frontend (5173)   |
                                  +------------------------------------+
                                                    |
                                                    | HTTP REST / JSON
                                                    v
                                  +------------------------------------+
                                  |     API Gateway (Port 8080)        |
                                  |     - Global CORS                  |
                                  |     - Route Mapping                |
                                  +------------------------------------+
                                          |                    ^
                                          | Discovers          | Registers
                                          v                    |
+-------------------+             +------------------------------------+
|  Eureka Registry  |<------------|        Eureka Client Services      |
|    (Port 8761)    |             +------------------------------------+
+-------------------+                               |
                                  +-----------------+-----------------+
                                  |                 |                 |
                                  v                 v                 v
                         +----------------+ +----------------+ +----------------+
                         |  User Service  | | Vehicle Service| | Booking Service|
                         |   (Port 8081)  | |   (Port 8082)  | |   (Port 8083)  |
                         +----------------+ +----------------+ +----------------+
                                  |                 ^                 |
                                  |                 |  OpenFeign HTTP |
                                  |                 +-----------------+
                                  |                         |
                                  v                         v
                         +---------------------------------------------+
                         |             PostgreSQL Database             |
                         |                 (Port 5432)                 |
                         |   Tables: users, vehicles, bookings         |
                         +---------------------------------------------+
```

### Communication Principles
1. **Zero Direct Frontend-to-Microservice Calls**: The React frontend routes 100% of API traffic through the **API Gateway** (`http://localhost:8080`).
2. **Service Discovery**: API Gateway resolves microservices dynamically through the **Netflix Eureka Service Registry** (`lb://USER-SERVICE`, `lb://VEHICLE-SERVICE`, `lb://BOOKING-SERVICE`).
3. **Inter-Service Communication**: `booking-service` calls `vehicle-service` via declarative **Spring Cloud OpenFeign** clients with JWT token relay.
4. **Data Isolation**: Each microservice maintains its domain logic and interacts with its dedicated tables (`users`, `vehicles`, `bookings`).

---

## 3. Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Backend Framework** | Java 25, Spring Boot 3.5.16 | Microservices foundation |
| **Service Discovery** | Spring Cloud Netflix Eureka Server 2025.0.3 | Service registry and heartbeat discovery |
| **Routing & Gateway** | Spring Cloud Gateway | Unified reverse proxy, routing, and CORS policy |
| **Inter-Service Calls**| Spring Cloud OpenFeign | Feign client with JWT request interceptors |
| **Persistence & ORM** | Spring Data JPA / Hibernate | Object-relational mapping |
| **Security & Auth** | Spring Security 6, JJWT 0.12.6 | BCrypt hashing & HMAC-SHA256 JWT tokens |
| **Database** | PostgreSQL 14+ | Relational data persistence |
| **Frontend** | React 18, Vite 5, React Router v6, Axios | Modern, responsive SPA UI |
| **Testing** | JUnit 5, Mockito, Spring Boot Test | Automated unit and integration tests |
| **API Documentation** | Springdoc OpenAPI 2.6.0 (Swagger UI) | Interactive REST API explorer |

---

## 4. Port Directory Map

| Service | Port | Endpoint / Health URL |
|---|---|---|
| **PostgreSQL Database** | `5432` | `jdbc:postgresql://localhost:5432/driveease` |
| **Eureka Discovery Server** | `8761` | [http://localhost:8761](http://localhost:8761) |
| **API Gateway** | `8080` | [http://localhost:8080](http://localhost:8080) |
| **User Service** | `8081` | [http://localhost:8081/swagger-ui.html](http://localhost:8081/swagger-ui.html) |
| **Vehicle Service** | `8082` | [http://localhost:8082/swagger-ui.html](http://localhost:8082/swagger-ui.html) |
| **Booking Service** | `8083` | [http://localhost:8083/swagger-ui.html](http://localhost:8083/swagger-ui.html) |
| **React Frontend** | `5173` | [http://localhost:5173](http://localhost:5173) |

---

## 5. Folder Structure

```
DriveEase/
├── pom.xml                     # Parent Maven Project Configuration
├── .env.example                # Global Environment Variables Template
├── README.md                   # Complete Platform Documentation
│
├── database/
│   └── schema.sql              # PostgreSQL DDL & Seed Data (Users, Vehicles, Bookings)
│
├── postman/
│   └── DriveEase.postman_collection.json # Complete Postman REST Collection
│
├── eureka-server/              # Service Registry (Port 8761)
│   ├── pom.xml
│   └── src/main/java/.../EurekaServerApplication.java
│
├── api-gateway/                # Spring Cloud API Gateway (Port 8080)
│   ├── pom.xml
│   └── src/main/java/.../ApiGatewayApplication.java
│
├── user-service/               # User Auth & Profile Microservice (Port 8081)
│   ├── pom.xml
│   └── src/main/java/.../
│       ├── controller/UserController.java
│       ├── entity/User.java
│       ├── repository/UserRepository.java
│       ├── security/JwtService.java
│       └── service/UserService.java
│
├── vehicle-service/            # Vehicle Asset Catalog Microservice (Port 8082)
│   ├── pom.xml
│   └── src/main/java/.../
│       ├── controller/VehicleController.java
│       ├── entity/Vehicle.java
│       ├── repository/VehicleRepository.java
│       └── service/VehicleService.java
│
├── booking-service/            # Booking & Overlap Engine Microservice (Port 8083)
│   ├── pom.xml
│   └── src/main/java/.../
│       ├── client/VehicleClient.java       (OpenFeign)
│       ├── controller/BookingController.java
│       ├── entity/Booking.java
│       ├── repository/BookingRepository.java
│       └── service/BookingService.java
│
└── frontend/                   # React + Vite Single Page Application (Port 5173)
    ├── package.json
    ├── vite.config.js
    ├── index.html
    └── src/
        ├── api/                # Axios Client & Microservice endpoints
        ├── components/         # Navbar, Footer, VehicleCard, Badges, Modals
        ├── context/            # AuthContext (JWT persistence, roles)
        └── pages/              # 13 Complete UI Pages (Home, Fleet, Book, Admin, etc.)
```

---

## 6. Prerequisites

Ensure the following runtimes are installed on your machine:
* **Java Development Kit (JDK) 25+** (Run `java -version`)
* **Apache Maven 3.8+** (Run `mvn -v`)
* **Node.js 18+ & npm 9+** (Run `node -v` and `npm -v`)
* **PostgreSQL 14+** (Run `psql --version` or ensure PostgreSQL service is active on port 5432)

---

## 7. Database Setup (PostgreSQL)

1. Open your PostgreSQL terminal (`psql`) or pgAdmin:
   ```bash
   psql -U postgres
   ```
2. Create the database:
   ```sql
   CREATE DATABASE driveease;
   ```
3. Execute the schema and realistic seed data script:
   ```bash
   psql -U postgres -d driveease -f "DriveEase/database/schema.sql"
   ```
   *Alternative:* Open `DriveEase/database/schema.sql` in pgAdmin Query Tool and execute it.
4. Database tables created:
   * `users`: Stores customer and admin credentials (BCrypt encrypted)
   * `vehicles`: Stores fleet assets across CAR, SUV, VAN, TRUCK, BIKE
   * `bookings`: Stores reservations, duration days, amounts, and statuses

---

## 8. Step-by-Step Startup Order

To allow services to register with Eureka and establish database connections properly, start the applications in this exact sequence:

### Step 1: PostgreSQL
Ensure PostgreSQL is running locally on port `5432`.

### Step 2: Eureka Server (Port 8761)
Open a new terminal:
```bash
cd DriveEase/eureka-server
mvn spring-boot:run
```
*Verification:* Open [http://localhost:8761](http://localhost:8761) in your browser. The Eureka Dashboard should display.

### Step 3: User Service (Port 8081)
Open a new terminal:
```bash
cd DriveEase/user-service
mvn spring-boot:run
```
*Verification:* Refresh [http://localhost:8761](http://localhost:8761). `USER-SERVICE` will appear under registered instances.

### Step 4: Vehicle Service (Port 8082)
Open a new terminal:
```bash
cd DriveEase/vehicle-service
mvn spring-boot:run
```
*Verification:* Refresh [http://localhost:8761](http://localhost:8761). `VEHICLE-SERVICE` will appear under registered instances.

### Step 5: Booking Service (Port 8083)
Open a new terminal:
```bash
cd DriveEase/booking-service
mvn spring-boot:run
```
*Verification:* Refresh [http://localhost:8761](http://localhost:8761). `BOOKING-SERVICE` will appear under registered instances.

### Step 6: API Gateway (Port 8080)
Open a new terminal:
```bash
cd DriveEase/api-gateway
mvn spring-boot:run
```
*Verification:* Refresh [http://localhost:8761](http://localhost:8761). `API-GATEWAY` will appear. Now all routes are active on port `8080`.

### Step 7: React Frontend (Port 5173)
Open a new terminal:
```bash
cd DriveEase/frontend
npm run dev
```
*Verification:* Open [http://localhost:5173](http://localhost:5173) in your browser.

---

## 9. Demo Credentials

| Role | Email | Password | Permissions |
|---|---|---|---|
| **System Administrator** | `admin@driveease.com` | `Admin@123` | Full Fleet CRUD, All Bookings, Status Overrides, Dashboard KPIs |
| **Retail Customer** | `john@example.com` | `User@123` | Browse Fleet, Create Bookings, View Own Bookings, Cancel, Return |

*(Note: In the login UI, you can click "Demo Customer" or "Demo Admin" for instant one-click credential auto-fill!)*

---

## 10. Booking Overlap & Rental Calculation Rules

### Overlap Prevention Algorithm
A new reservation for a vehicle is **rejected with HTTP 409 Conflict** if:
$$\text{newStart} < \text{existingEnd} \quad \text{AND} \quad \text{newEnd} > \text{existingStart}$$
Only bookings with active statuses (`RESERVED` or `ACTIVE`) trigger conflicts. Cancelled and completed bookings do not block new reservations.

### Rental Calculation Rule
* **Total Days**: Calculated between `startDate` and `endDate` (exclusive of end day, with a minimum of 1 day):
  $$\text{totalDays} = \max(1, \text{DaysBetween}(\text{startDate}, \text{endDate}))$$
* **Total Amount**:
  $$\text{totalAmount} = \text{totalDays} \times \text{pricePerDay}$$

*Example:*
* Daily rate: ₹2,000
* Start: `2026-10-01`, End: `2026-10-04`
* Total Days: 3 days
* Total Price: ₹6,000

---

## 11. API Reference (via API Gateway `http://localhost:8080`)

### User Service (`/api/users/**`)
| Method | Endpoint | Access | Description |
|---|---|---|---|
| `POST` | `/api/users/signup` | Public | Register new customer or admin account |
| `POST` | `/api/users/signin` | Public | Authenticate and obtain JWT token |
| `GET` | `/api/users/profile`| Authenticated | Retrieve current user profile |
| `GET` | `/api/users` | Admin Only | List all registered users |

### Vehicle Service (`/api/vehicles/**`)
| Method | Endpoint | Access | Description |
|---|---|---|---|
| `GET` | `/api/vehicles` | Public | List all vehicles with optional `?type=` and `?status=` |
| `GET` | `/api/vehicles/available` | Public | List all vehicles with `AVAILABLE` status |
| `GET` | `/api/vehicles/{id}` | Public | Retrieve detailed specs for a vehicle |
| `POST` | `/api/vehicles` | Admin Only | Add a new vehicle to the fleet |
| `PUT` | `/api/vehicles/{id}` | Admin Only | Update vehicle specifications |
| `DELETE`| `/api/vehicles/{id}` | Admin Only | Remove vehicle from fleet |
| `PATCH`| `/api/vehicles/{id}/status` | Authenticated | Update status (`AVAILABLE`, `RESERVED`, etc.) |

### Booking Service (`/api/bookings/**`)
| Method | Endpoint | Access | Description |
|---|---|---|---|
| `POST` | `/api/bookings` | Authenticated | Create a booking (overlap checked & status updated) |
| `GET` | `/api/bookings/my` | Authenticated | View logged-in customer's reservations |
| `GET` | `/api/bookings/{id}`| Owner / Admin | View detailed receipt for a booking |
| `GET` | `/api/bookings` | Admin Only | View all bookings across the platform |
| `PUT` | `/api/bookings/{id}/cancel` | Owner / Admin | Cancel a reserved booking |
| `PUT` | `/api/bookings/{id}/return` | Owner / Admin | Return vehicle (marks `COMPLETED`, releases vehicle) |
| `GET` | `/api/bookings/vehicle/{vehicleId}` | Authenticated | View reservation dates for a vehicle |

---

## 12. Automated Testing

### Running Backend Unit & Integration Tests
Execute from the `DriveEase` root directory:
```bash
mvn clean test
```
All modules run automated tests covering:
* **Case 1**: Vehicle available + valid dates $\rightarrow$ Successful booking
* **Case 2**: Same vehicle + overlapping dates $\rightarrow$ Booking rejected with `409 Conflict`
* **Case 3**: Same vehicle + non-overlapping dates $\rightarrow$ Booking permitted
* **Case 4**: End date before start date $\rightarrow$ Validation error (`400 Bad Request`)
* **Case 5**: Unauthorized action without token $\rightarrow$ `401 Unauthorized`
* **Case 6**: USER role accessing ADMIN endpoint $\rightarrow$ `403 Forbidden`
* **Case 7**: Return active booking $\rightarrow$ Vehicle status restored to `AVAILABLE`
* **Case 8**: Return already completed booking $\rightarrow$ Error rejected

### Postman Testing
1. Launch Postman.
2. Click **Import** $\rightarrow$ select `DriveEase/postman/DriveEase.postman_collection.json`.
3. Execute **"Sign In (Customer)"** or **"Sign In (Admin)"**.
4. The test scripts automatically store the returned JWT into the collection's `token` and `adminToken` variables!
5. All subsequent requests automatically inherit the `Authorization: Bearer {{token}}` header.

---

## 13. Troubleshooting & Common Fixes

| Issue | Cause | Solution |
|---|---|---|
| **Port 8080, 8761, or 5432 already in use** | Another process is holding the port | Run `netstat -ano \| findstr :8080` (Windows) to identify the PID and terminate it with `taskkill /PID <PID> /F`. |
| **503 Service Unavailable on Gateway** | Gateway cannot reach microservice | Ensure the microservice is running and listed on the Eureka dashboard at `http://localhost:8761`. |
| **PostgreSQL connection refused** | Database credentials or server offline | Verify PostgreSQL is running on port 5432 and credentials in `application.yml` match (`postgres`/`postgres`). |
| **CORS errors in browser** | Request made to direct service port | Ensure the React frontend calls `http://localhost:8080` (API Gateway) and not direct service ports (8081/8082/8083). |
