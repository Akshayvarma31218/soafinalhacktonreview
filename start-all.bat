@echo off
title DriveEase Platform Launcher
echo ====================================================================
echo Starting DriveEase Fleet Lifecycle ^& Rental Management Platform
echo ====================================================================

echo 1. Starting Eureka Service Registry (Port 8761)...
start "1. Eureka Server (8761)" cmd /k "cd /d %~dp0 && java -jar eureka-server\target\eureka-server-1.0.0.jar"
echo Waiting 10 seconds for Eureka to initialize...
timeout /t 10 /nobreak > nul

echo 2. Starting User Service (Port 8081)...
start "2. User Service (8081)" cmd /k "cd /d %~dp0 && java -jar user-service\target\user-service-1.0.0.jar"

echo 3. Starting Vehicle Service (Port 8082)...
start "3. Vehicle Service (8082)" cmd /k "cd /d %~dp0 && java -jar vehicle-service\target\vehicle-service-1.0.0.jar"

echo 4. Starting Booking Service (Port 8083)...
start "4. Booking Service (8083)" cmd /k "cd /d %~dp0 && java -jar booking-service\target\booking-service-1.0.0.jar"

echo Waiting 12 seconds for microservices to register with Eureka...
timeout /t 12 /nobreak > nul

echo 5. Starting API Gateway (Port 8080)...
start "5. API Gateway (8080)" cmd /k "cd /d %~dp0 && java -jar api-gateway\target\api-gateway-1.0.0.jar"

echo 6. Starting React Frontend (Port 5173)...
start "6. React Frontend (5173)" cmd /k "cd /d %~dp0frontend && npm run dev"

echo ====================================================================
echo All services launched!
echo Eureka Registry: http://localhost:8761
echo API Gateway:     http://localhost:8080
echo React Frontend:  http://localhost:5173
echo ====================================================================
pause
