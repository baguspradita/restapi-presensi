$body = @{
    nama_lengkap = "Test User Baru"
    nip = "999001"
    email = "testbaru@example.com"
    password = "password123"
    password_confirmation = "password123"
    no_tlpn = "081234567890"
    jabatan = "Staff IT"
    departemen = "IT"
} | ConvertTo-Json

Write-Host "Testing Register API without 'name' field..." -ForegroundColor Cyan
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:8000/api/auth/register" `
        -Method Post `
        -Body $body `
        -ContentType "application/json"

    Write-Host "Success! Registration successful!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Response:" -ForegroundColor Yellow
    $response | ConvertTo-Json -Depth 5
} catch {
    Write-Host "Error during registration:" -ForegroundColor Red
    Write-Host $_.Exception.Message
    if ($_.ErrorDetails.Message) {
        Write-Host "Error Details:" -ForegroundColor Yellow
        $_.ErrorDetails.Message
    }
}
