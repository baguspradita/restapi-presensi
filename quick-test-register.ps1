$body = '{"nama_lengkap":"Test User Baru","nip":"999001","email":"testbaru@example.com","password":"password123","password_confirmation":"password123","no_tlpn":"081234567890","jabatan":"Staff IT","departemen":"IT"}'

Invoke-RestMethod -Uri "http://127.0.0.1:8000/api/auth/register" -Method Post -Body $body -ContentType "application/json" | ConvertTo-Json
