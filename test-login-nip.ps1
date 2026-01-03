# Quick Test - Login dengan NIP untuk semua user
$baseUrl = "http://127.0.0.1:8000/api"

Write-Host "`n=== TEST LOGIN DENGAN NIP ===" -ForegroundColor Cyan

$users = @(
    @{name="Admin"; nip="199001012020011001"; role="admin"},
    @{name="John"; nip="199501012020011002"; role="user"},
    @{name="Jane"; nip="199601012020012003"; role="user"},
    @{name="Bob"; nip="199701012020011004"; role="user"}
)

foreach ($user in $users) {
    Write-Host "`n---" -ForegroundColor Gray
    Write-Host "Testing: $($user.name) - NIP: $($user.nip)" -ForegroundColor Green

    $loginBody = @{
        nip = $user.nip
        password = "password123"
    } | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "$baseUrl/auth/login" `
            -Method Post `
            -Headers @{"Content-Type"="application/json"; "Accept"="application/json"} `
            -Body $loginBody

        Write-Host "✅ SUCCESS - $($response.data.user.name)" -ForegroundColor Green
        Write-Host "   NIP: $($response.data.user.nip)" -ForegroundColor Cyan
        Write-Host "   Jabatan: $($response.data.user.jabatan)" -ForegroundColor Cyan
        Write-Host "   Role: $($response.data.user.role)" -ForegroundColor Yellow
    } catch {
        Write-Host "❌ FAILED!" -ForegroundColor Red
        if ($_.ErrorDetails.Message) {
            $errorDetail = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host ($errorDetail | ConvertTo-Json)
        }
    }
}

Write-Host "`n=== TEST COMPLETE ===" -ForegroundColor Cyan
