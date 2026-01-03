# Test Seeded Users Script
# Pastikan server Laravel sudah running: php artisan serve
# Pastikan sudah run: php artisan db:seed

$baseUrl = "http://127.0.0.1:8000/api"
$headers = @{
    "Content-Type" = "application/json"
    "Accept" = "application/json"
}

Write-Host "`n=== TESTING SEEDED USERS ===" -ForegroundColor Cyan
Write-Host "Base URL: $baseUrl`n" -ForegroundColor Yellow

# Array of seeded users
$users = @(
    @{name="Admin User"; email="admin@example.com"; role="admin"},
    @{name="John Doe"; email="john@example.com"; role="user"},
    @{name="Jane Smith"; email="jane@example.com"; role="user"},
    @{name="Bob Johnson"; email="bob@example.com"; role="user"},
    @{name="Alice Williams"; email="alice@example.com"; role="user"},
    @{name="Test User"; email="test@example.com"; role="user"}
)

$successCount = 0
$failCount = 0

foreach ($user in $users) {
    Write-Host "`n---`n" -ForegroundColor Gray
    Write-Host "Testing: $($user.name) ($($user.role))" -ForegroundColor Green
    Write-Host "Email: $($user.email)" -ForegroundColor Cyan

    # Test Login
    $loginBody = @{
        email = $user.email
        password = "password123"
    } | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "$baseUrl/auth/login" -Method Post -Headers $headers -Body $loginBody
        Write-Host "✅ Login Success!" -ForegroundColor Green

        # Display user info
        Write-Host "User ID: $($response.data.user.id)" -ForegroundColor Yellow
        Write-Host "Name: $($response.data.user.name)" -ForegroundColor Yellow
        Write-Host "Role: $($response.data.user.role)" -ForegroundColor Yellow

        $token = $response.data.token
        Write-Host "Token: $($token.Substring(0, 50))..." -ForegroundColor Gray

        # Test Get Profile
        $authHeaders = @{
            "Authorization" = "Bearer $token"
            "Accept" = "application/json"
        }

        Start-Sleep -Milliseconds 500

        try {
            $profileResponse = Invoke-RestMethod -Uri "$baseUrl/auth/profile" -Method Get -Headers $authHeaders
            Write-Host "✅ Profile Retrieved!" -ForegroundColor Green

            # Test Logout
            Start-Sleep -Milliseconds 500

            $logoutResponse = Invoke-RestMethod -Uri "$baseUrl/auth/logout" -Method Post -Headers $authHeaders
            Write-Host "✅ Logout Success!" -ForegroundColor Green

            $successCount++
        } catch {
            Write-Host "❌ Profile/Logout Failed!" -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor Red
            $failCount++
        }

    } catch {
        Write-Host "❌ Login Failed!" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        $failCount++
    }
}

Write-Host "`n=== TEST SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total Users: $($users.Count)" -ForegroundColor White
Write-Host "✅ Success: $successCount" -ForegroundColor Green
Write-Host "❌ Failed: $failCount" -ForegroundColor Red

if ($failCount -eq 0) {
    Write-Host "`n🎉 All tests passed successfully!" -ForegroundColor Green
} else {
    Write-Host "`n⚠️ Some tests failed. Please check the errors above." -ForegroundColor Yellow
}

Write-Host "`n=== TESTING COMPLETED ===" -ForegroundColor Cyan
