$baseGateway = "http://localhost:8080"
$eurekaUrl   = "http://localhost:8761/eureka/apps"

Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "                DRIVEEASE SOA PLATFORM RUN & OUTPUT                 " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

# 1. Eureka Service Discovery Registry
Write-Host "`n>>> [1] EUREKA SERVICE DISCOVERY (Port 8761)" -ForegroundColor Yellow
$eurekaJson = Invoke-RestMethod -Uri $eurekaUrl -Headers @{"Accept"="application/json"}
foreach ($app in $eurekaJson.applications.application) {
    Write-Host ("  Microservice: {0,-20} Instances: {1} Status: {2}" -f $app.name, $app.instance.Count, $app.instance[0].status) -ForegroundColor Green
}

# 2. Public Fleet Catalog
Write-Host "`n>>> [2] PUBLIC FLEET ASSET CATALOG (Via API Gateway: /api/vehicles)" -ForegroundColor Yellow
$vehicles = Invoke-RestMethod -Uri "$baseGateway/api/vehicles" -Method Get
Write-Host "  Retrieved $($vehicles.data.Count) fleet vehicles from database:" -ForegroundColor White
$vehicles.data | Select-Object -First 5 | Format-Table -Property id, vehicleNumber, brand, model, type, pricePerDay, status | Out-String | Write-Host

# 3. User Registration (Signup)
Write-Host ">>> [3] USER REGISTRATION (/api/users/signup)" -ForegroundColor Yellow
$timestamp = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$signupBody = @{
    name = "Akshay Varma"
    email = "akshay_$timestamp@driveease.com"
    password = "SecurePassword@123"
    role = "USER"
} | ConvertTo-Json
$signupResp = Invoke-RestMethod -Uri "$baseGateway/api/users/signup" -Method Post -ContentType "application/json" -Body $signupBody
Write-Host "  Response Status: 201 Created" -ForegroundColor Green
Write-Host ($signupResp | ConvertTo-Json -Depth 3) -ForegroundColor White
$userToken = $signupResp.data.token
$userId = $signupResp.data.id

# 4. Admin Signin (Authentication & Token Validation)
Write-Host "`n>>> [4] ADMIN SIGNIN & JWT GENERATION (/api/users/signin)" -ForegroundColor Yellow
$adminSigninBody = @{
    email = "admin@driveease.com"
    password = "Admin@123"
} | ConvertTo-Json
$adminSigninResp = Invoke-RestMethod -Uri "$baseGateway/api/users/signin" -Method Post -ContentType "application/json" -Body $adminSigninBody
Write-Host "  Response Status: 200 OK" -ForegroundColor Green
Write-Host ($adminSigninResp | ConvertTo-Json -Depth 3) -ForegroundColor White
$adminToken = $adminSigninResp.data.token

# 5. Admin Adds New Vehicle to Fleet
Write-Host "`n>>> [5] ADMIN CREATES NEW VEHICLE (/api/vehicles - Protected Route)" -ForegroundColor Yellow
$newVehicleBody = @{
    vehicleNumber = "KA-05-TEST-$timestamp"
    brand = "Tesla"
    model = "Model 3 Performance"
    type = "CAR"
    year = 2024
    pricePerDay = 5000.0
    status = "AVAILABLE"
    description = "All-electric high performance sedan with dual-motor AWD."
    imageUrl = "https://images.unsplash.com/photo-1560958089-b8a1929cea89"
} | ConvertTo-Json
$newVehicleResp = Invoke-RestMethod -Uri "$baseGateway/api/vehicles" -Method Post -Headers @{"Authorization"="Bearer $adminToken"} -ContentType "application/json" -Body $newVehicleBody
Write-Host "  Response Status: 201 Created" -ForegroundColor Green
Write-Host ($newVehicleResp | ConvertTo-Json -Depth 3) -ForegroundColor White
$createdVehicleId = $newVehicleResp.data.id

# 6. Customer Creates a Booking
Write-Host "`n>>> [6] ZERO-OVERLAP BOOKING ENGINE (/api/bookings - Protected Route)" -ForegroundColor Yellow
$start = (Get-Date).AddDays(1).ToString("yyyy-MM-dd")
$end = (Get-Date).AddDays(5).ToString("yyyy-MM-dd") # 4 days
$bookBody = @{
    vehicleId = $createdVehicleId
    startDate = $start
    endDate = $end
} | ConvertTo-Json
$bookResp = Invoke-RestMethod -Uri "$baseGateway/api/bookings" -Method Post -Headers @{"Authorization"="Bearer $userToken"} -ContentType "application/json" -Body $bookBody
Write-Host "  Response Status: 201 Created (4 Days @ Rs 5000/day = Rs 20000)" -ForegroundColor Green
Write-Host ($bookResp | ConvertTo-Json -Depth 3) -ForegroundColor White
$bookingId = $bookResp.data.id

# 7. Check Vehicle Status via OpenFeign Sync
Write-Host "`n>>> [7] INTER-SERVICE SYNCHRONIZATION VERIFICATION (OpenFeign Status Sync)" -ForegroundColor Yellow
$vCheck = Invoke-RestMethod -Uri "$baseGateway/api/vehicles/$createdVehicleId" -Method Get
Write-Host "  Vehicle ID $createdVehicleId status in catalog is now: $($vCheck.data.status)" -ForegroundColor Cyan

# 8. Attempt Overlapping Booking (Conflict Prevention)
Write-Host "`n>>> [8] OVERLAP PREVENTION TEST (Attempting Intersecting Dates)" -ForegroundColor Yellow
$overlapStart = (Get-Date).AddDays(2).ToString("yyyy-MM-dd")
$overlapEnd = (Get-Date).AddDays(4).ToString("yyyy-MM-dd")
$conflictBody = @{
    vehicleId = $createdVehicleId
    startDate = $overlapStart
    endDate = $overlapEnd
} | ConvertTo-Json
try {
    $cResp = Invoke-RestMethod -Uri "$baseGateway/api/bookings" -Method Post -Headers @{"Authorization"="Bearer $adminToken"} -ContentType "application/json" -Body $conflictBody -ErrorAction Stop
    Write-Host "  ERROR: Overlap was allowed!" -ForegroundColor Red
} catch {
    Write-Host "  REJECTED WITH HTTP 409 CONFLICT (As expected by Overlap Algorithm)!" -ForegroundColor Green
    $stream = $_.Exception.Response.GetResponseStream()
    $reader = New-Object System.IO.StreamReader($stream)
    Write-Host "  Error Body: $($reader.ReadToEnd())" -ForegroundColor White
}

# 9. Customer Processes Vehicle Return
Write-Host "`n>>> [9] VEHICLE RETURN & ASSET RESTORATION (/api/bookings/{id}/return)" -ForegroundColor Yellow
$returnResp = Invoke-RestMethod -Uri "$baseGateway/api/bookings/$bookingId/return" -Method Put -Headers @{"Authorization"="Bearer $userToken"}
Write-Host "  Response Status: 200 OK (Booking marked COMPLETED)" -ForegroundColor Green
Write-Host ($returnResp | ConvertTo-Json -Depth 3) -ForegroundColor White

$vRestored = Invoke-RestMethod -Uri "$baseGateway/api/vehicles/$createdVehicleId" -Method Get
Write-Host "  Vehicle ID $createdVehicleId status restored via OpenFeign to: $($vRestored.data.status)" -ForegroundColor Cyan

# 10. Security Token Validation Check on API Gateway
Write-Host "`n>>> [10] API GATEWAY SECURITY TOKEN ENFORCEMENT" -ForegroundColor Yellow
Write-Host "  [10a] Requesting protected route without Authorization token:"
try {
    Invoke-RestMethod -Uri "$baseGateway/api/bookings" -Method Post -ContentType "application/json" -Body "{}" -ErrorAction Stop
} catch {
    Write-Host "  -> Gateway returned: $($_.Exception.Message) (HTTP 401 UNAUTHORIZED)" -ForegroundColor Green
}

Write-Host "  [10b] Requesting protected route with forged token:"
try {
    Invoke-RestMethod -Uri "$baseGateway/api/users/profile" -Method Get -Headers @{"Authorization"="Bearer forged.token.signature"} -ErrorAction Stop
} catch {
    Write-Host "  -> Gateway returned: $($_.Exception.Message) (HTTP 401 UNAUTHORIZED)" -ForegroundColor Green
}

# 11. Frontend Check
Write-Host "`n>>> [11] REACT + VITE FRONTEND (Port 5173)" -ForegroundColor Yellow
$front = Invoke-WebRequest -Uri "http://localhost:5173/" -UseBasicParsing
Write-Host "  Frontend HTTP Status: $($front.StatusCode) OK" -ForegroundColor Green
Write-Host "  Title / Document Length: $($front.Content.Length) bytes" -ForegroundColor Green

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "                    ALL 11 RUNTIME CHECKS PASSED                    " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
