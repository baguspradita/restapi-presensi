# Quick Test Script - Diagnosis
$baseUrl = "http://127.0.0.1:8000/api"

Write-Host "`n=== API TEST DIAGNOSIS ===" -ForegroundColor Cyan
Write-Host "Base URL: $baseUrl`n" -ForegroundColor Yellow

# Test 1: Register dengan field lengkap (sesuai schema baru)
Write-Host "Test 1: Register dengan field LENGKAP..." -ForegroundColor Green
$registerFullBody = @{
    name = "Test User"
    nama_lengkap = "Test User Full Name"
    nip = "200001012020011010"
    email = "testbaru@example.com"
    password = "password123"
    password_confirmation = "password123"
    no_tlpn = "081234567899"
    jabatan = "Staff Test"
    departemen = "Testing"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/auth/register" `
        -Method Post `
        -Headers @{"Content-Type"="application/json"; "Accept"="application/json"} `
        -Body $registerFullBody
    Write-Host "✅ SUCCESS!" -ForegroundColor Green
    Write-Host ($response | ConvertTo-Json -Depth 10)
    $token = $response.data.token
} catch {
    Write-Host "❌ FAILED!" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
    } else {
        Write-Host $_.Exception.Message
    }
}

Write-Host "`n---`n"

# Test 2: Register tanpa field baru (akan error)
Write-Host "Test 2: Register TANPA field baru (expected error)..." -ForegroundColor Yellow
$registerOldBody = @{
    name = "Old Test"
    email = "oldtest@example.com"
    password = "password123"
    password_confirmation = "password123"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/auth/register" `
        -Method Post `
        -Headers @{"Content-Type"="application/json"; "Accept"="application/json"} `
        -Body $registerOldBody
    Write-Host "✅ SUCCESS!" -ForegroundColor Green
    Write-Host ($response | ConvertTo-Json -Depth 10)
} catch {
    Write-Host "❌ EXPECTED ERROR!" -ForegroundColor Yellow
    if ($_.ErrorDetails.Message) {
        $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
    } else {
        Write-Host $_.Exception.Message
    }
}

Write-Host "`n---`n"

# Test 3: Login dengan user yang sudah di-seed
Write-Host "Test 3: Login dengan seeded user..." -ForegroundColor Green
$loginBody = @{
    email = "admin@example.com"
    password = "password123"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/auth/login" `
        -Method Post `
        -Headers @{"Content-Type"="application/json"; "Accept"="application/json"} `
        -Body $loginBody
    Write-Host "✅ SUCCESS!" -ForegroundColor Green
    Write-Host "User: $($response.data.user.name)" -ForegroundColor Cyan
    Write-Host "NIP: $($response.data.user.nip)" -ForegroundColor Cyan
    Write-Host "Jabatan: $($response.data.user.jabatan)" -ForegroundColor Cyan
    Write-Host "Departemen: $($response.data.user.departemen)" -ForegroundColor Cyan
    $token = $response.data.token
    Write-Host "Token: $($token.Substring(0,50))..." -ForegroundColor Gray
} catch {
    Write-Host "❌ FAILED!" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
    } else {
        Write-Host $_.Exception.Message
    }
}

Write-Host "`n---`n"

# Test 4: Get Profile (jika login berhasil)
if ($token) {
    Write-Host "Test 4: Get Profile dengan token..." -ForegroundColor Green
    try {
        $response = Invoke-RestMethod -Uri "$baseUrl/auth/profile" `
            -Method Get `
            -Headers @{"Authorization"="Bearer $token"; "Accept"="application/json"}
        Write-Host "✅ SUCCESS!" -ForegroundColor Green
        Write-Host ($response | ConvertTo-Json -Depth 10)
    } catch {
        Write-Host "❌ FAILED!" -ForegroundColor Red
        if ($_.ErrorDetails.Message) {
            $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
        } else {
            Write-Host $_.Exception.Message
        }
    }
}

Write-Host "`n=== DIAGNOSIS COMPLETE ===" -ForegroundColor Cyan
