# Quick Login Test
$baseUrl = "http://127.0.0.1:8000/api"

Write-Host "`n=== QUICK LOGIN TEST ===" -ForegroundColor Cyan

# Test Login
Write-Host "`nTest: Login as Admin..." -ForegroundColor Green
$loginBody = @{
    nip = "199001012020011001"
    password = "password123"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/auth/login" `
        -Method Post `
        -Headers @{"Content-Type"="application/json"; "Accept"="application/json"} `
        -Body $loginBody

    Write-Host "✅ LOGIN SUCCESS!" -ForegroundColor Green
    Write-Host "User: $($response.data.user.name)" -ForegroundColor Cyan
    Write-Host "Email: $($response.data.user.email)" -ForegroundColor Cyan
    Write-Host "NIP: $($response.data.user.nip)" -ForegroundColor Cyan
    Write-Host "Jabatan: $($response.data.user.jabatan)" -ForegroundColor Cyan
    Write-Host "Role: $($response.data.user.role)" -ForegroundColor Yellow
    $token = $response.data.token
    Write-Host "`nToken: $($token.Substring(0,60))..." -ForegroundColor Gray

    # Test Profile
    Write-Host "`n---`n"
    Write-Host "Test: Get Profile with token..." -ForegroundColor Green
    $profileResponse = Invoke-RestMethod -Uri "$baseUrl/auth/profile" `
        -Method Get `
        -Headers @{"Authorization"="Bearer $token"; "Accept"="application/json"}

    Write-Host "✅ GET PROFILE SUCCESS!" -ForegroundColor Green
    Write-Host ($profileResponse.data.user | Format-List | Out-String)

} catch {
    Write-Host "❌ ERROR!" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host ($errorDetail | ConvertTo-Json -Depth 10)
    } else {
        Write-Host $_.Exception.Message
    }
}

Write-Host "`n=== TEST COMPLETE ===" -ForegroundColor Cyan
