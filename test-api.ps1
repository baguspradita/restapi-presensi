# REST API Test Script
# Pastikan server Laravel sudah running: php artisan serve

$baseUrl = "http://127.0.0.1:8000/api"
$headers = @{
    "Content-Type" = "application/json"
    "Accept" = "application/json"
}

Write-Host "`n=== REST API TESTING ===" -ForegroundColor Cyan
Write-Host "Base URL: $baseUrl`n" -ForegroundColor Yellow

# 1. Test Register
Write-Host "1. Testing Register Endpoint..." -ForegroundColor Green
$registerBody = @{
    name = "Test User"
    email = "test@example.com"
    password = "password123"
    password_confirmation = "password123"
} | ConvertTo-Json

try {
    $registerResponse = Invoke-RestMethod -Uri "$baseUrl/auth/register" -Method Post -Headers $headers -Body $registerBody
    Write-Host "✅ Register Success!" -ForegroundColor Green
    Write-Host ($registerResponse | ConvertTo-Json -Depth 10)
    $token = $registerResponse.data.token
    Write-Host "`nToken saved: $token" -ForegroundColor Yellow
} catch {
    Write-Host "❌ Register Failed!" -ForegroundColor Red
    Write-Host $_.Exception.Message
}

Write-Host "`n---`n"

# 2. Test Login
Write-Host "2. Testing Login Endpoint..." -ForegroundColor Green
$loginBody = @{
    email = "test@example.com"
    password = "password123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/auth/login" -Method Post -Headers $headers -Body $loginBody
    Write-Host "✅ Login Success!" -ForegroundColor Green
    Write-Host ($loginResponse | ConvertTo-Json -Depth 10)
    $token = $loginResponse.data.token
    Write-Host "`nToken updated: $token" -ForegroundColor Yellow
} catch {
    Write-Host "❌ Login Failed!" -ForegroundColor Red
    Write-Host $_.Exception.Message
}

Write-Host "`n---`n"

# 3. Test Get Profile (Protected)
if ($token) {
    Write-Host "3. Testing Get Profile Endpoint (Protected)..." -ForegroundColor Green
    $authHeaders = @{
        "Authorization" = "Bearer $token"
        "Accept" = "application/json"
    }

    try {
        $profileResponse = Invoke-RestMethod -Uri "$baseUrl/auth/profile" -Method Get -Headers $authHeaders
        Write-Host "✅ Get Profile Success!" -ForegroundColor Green
        Write-Host ($profileResponse | ConvertTo-Json -Depth 10)
    } catch {
        Write-Host "❌ Get Profile Failed!" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }

    Write-Host "`n---`n"

    # 4. Test Logout (Protected)
    Write-Host "4. Testing Logout Endpoint (Protected)..." -ForegroundColor Green

    try {
        $logoutResponse = Invoke-RestMethod -Uri "$baseUrl/auth/logout" -Method Post -Headers $authHeaders
        Write-Host "✅ Logout Success!" -ForegroundColor Green
        Write-Host ($logoutResponse | ConvertTo-Json -Depth 10)
    } catch {
        Write-Host "❌ Logout Failed!" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
} else {
    Write-Host "⚠️ No token available. Skipping protected endpoints." -ForegroundColor Yellow
}

Write-Host "`n---`n"

# 5. Test Error Cases
Write-Host "5. Testing Error Cases..." -ForegroundColor Green

# 5a. Invalid Login
Write-Host "`n5a. Testing Invalid Login..." -ForegroundColor Cyan
$invalidLoginBody = @{
    email = "test@example.com"
    password = "wrongpassword"
} | ConvertTo-Json

try {
    $errorResponse = Invoke-RestMethod -Uri "$baseUrl/auth/login" -Method Post -Headers $headers -Body $invalidLoginBody
} catch {
    Write-Host "✅ Expected Error Caught!" -ForegroundColor Green
    $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
}

# 5b. Duplicate Email Registration
Write-Host "`n5b. Testing Duplicate Email..." -ForegroundColor Cyan
$duplicateBody = @{
    name = "Another User"
    email = "test@example.com"
    password = "password123"
    password_confirmation = "password123"
} | ConvertTo-Json

try {
    $errorResponse = Invoke-RestMethod -Uri "$baseUrl/auth/register" -Method Post -Headers $headers -Body $duplicateBody
} catch {
    Write-Host "✅ Expected Error Caught!" -ForegroundColor Green
    $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
}

# 5c. Weak Password
Write-Host "`n5c. Testing Weak Password..." -ForegroundColor Cyan
$weakPasswordBody = @{
    name = "Test User 2"
    email = "test2@example.com"
    password = "123"
    password_confirmation = "123"
} | ConvertTo-Json

try {
    $errorResponse = Invoke-RestMethod -Uri "$baseUrl/auth/register" -Method Post -Headers $headers -Body $weakPasswordBody
} catch {
    Write-Host "✅ Expected Error Caught!" -ForegroundColor Green
    $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
}

Write-Host "`n=== TESTING COMPLETED ===" -ForegroundColor Cyan
