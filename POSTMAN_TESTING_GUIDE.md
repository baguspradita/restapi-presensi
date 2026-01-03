# Panduan Testing API dengan Postman

## âš ï¸ PENTING - Field Baru yang Wajib!

Setelah update schema, ada **field baru yang WAJIB diisi** saat register:
- `nama_lengkap` (required)
- `nip` (required, unique)

Field opsional:
- `no_tlpn` (optional)
- `jabatan` (optional)  
- `departemen` (optional)

---

## FACE VERIFICATION (10 Foto, hanya jika belum terverifikasi)

- Endpoint: `POST /api/face/verify`
- Akses: `Authorization: Bearer {token}` dan hanya jika `is_face_verified == false`
- Body (form-data): wajib **10 file** gambar dengan key berulang `photos[]`
- Validasi utama:
  - `photos` harus array berukuran tepat 10 (`size:10`)
  - `photos.*` harus `image`, maks 5 MB per file
- Respons sukses (200):
```json
{
  "success": true,
  "message": "Verifikasi wajah berhasil",
  "data": {
    "is_face_verified": true,
    "uploaded_files": 10
  }
}
```
- Contoh error:
  - Sudah terverifikasi:
```json
{ "success": false, "message": "Wajah sudah terverifikasi" }
```
  - File tidak tepat 10:
```json
{ "message": "The photos must contain 10 items.", "errors": { "photos": ["The photos must contain 10 items."] } }
```
- Contoh curl:
```bash
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -F "photos[]=@/path/p1.jpg" \
  -F "photos[]=@/path/p2.jpg" \
  -F "photos[]=@/path/p3.jpg" \
  -F "photos[]=@/path/p4.jpg" \
  -F "photos[]=@/path/p5.jpg" \
  -F "photos[]=@/path/p6.jpg" \
  -F "photos[]=@/path/p7.jpg" \
  -F "photos[]=@/path/p8.jpg" \
  -F "photos[]=@/path/p9.jpg" \
  -F "photos[]=@/path/p10.jpg" \
  http://127.0.0.1:8000/api/face/verify
```

## ðŸ”§ Setup Postman

### 1. Pastikan Server Running
Buka terminal dan jalankan:
```bash
php artisan serve
```

Server akan berjalan di: `http://127.0.0.1:8000`

---

## ðŸ“ Testing Endpoints

### 1. REGISTER (POST)

**URL:** `http://127.0.0.1:8000/api/auth/register`

**Method:** POST

**Headers:**
```
Content-Type: application/json
Accept: application/json
```

**Body (raw - JSON):**
```json
{
  "nama_lengkap": "Test User Full Name",
  "nip": "200001012020011010",
  "email": "testuser@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "no_tlpn": "081234567890",
  "jabatan": "Staff IT",
  "departemen": "IT"
}
```

**Expected Success Response (201):**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": 7,
      "nama_lengkap": "Test User Full Name",
      "nip": "200001012020011010",
      "email": "testuser@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Staff IT",
      "departemen": "IT",
      "role": "user",
      "is_face_verified": false,
      "created_at": "2025-12-12T12:00:00.000000Z"
    },
    "token": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  }
}
```

**Validation Error Response (400):**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": {
    "nama_lengkap": ["The nama lengkap field is required."],
    "nip": ["The nip field is required."]
  }
}
```

---

### 2. LOGIN (POST)

**URL:** `http://127.0.0.1:8000/api/auth/login`

**Method:** POST

**Headers:**
```
Content-Type: application/json
Accept: application/json
```

**Body (raw - JSON):**
```json
{
  "nip": "199001012020011001",
  "password": "password123"
}
```

**Expected Success Response (200):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "nama_lengkap": "Administrator System",
      "nip": "199001012020011001",
      "email": "admin@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Administrator",
      "departemen": "IT",
      "role": "admin",
      "is_face_verified": false
    },
    "token": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  }
}
```

**âš ï¸ SIMPAN TOKEN INI** - Akan digunakan untuk endpoint protected!

---

### 3. GET PROFILE (GET) - Protected

**URL:** `http://127.0.0.1:8000/api/auth/profile`

**Method:** GET

**Headers:**
```
Authorization: Bearer {TOKEN_DARI_LOGIN}
Accept: application/json
```

**Cara set token di Postman:**
1. Klik tab "Authorization"
2. Type: pilih "Bearer Token"
3. Paste token yang didapat dari login
4. ATAU set manual di Headers:
   - Key: `Authorization`
   - Value: `Bearer {token_anda}`

**Expected Success Response (200):**
```json
{
  "status": "success",
  "data": {
    "user": {
      "id": 1,
      "nama_lengkap": "Administrator System",
      "nip": "199001012020011001",
      "email": "admin@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Administrator",
      "departemen": "IT",
      "role": "admin",
      "is_face_verified": false,
      "created_at": "2025-12-12T12:00:00.000000Z"
    }
  }
}
```

**Error Response (401):**
```json
{
  "message": "Unauthenticated."
}
```

---

### 4. LOGOUT (POST) - Protected

**URL:** `http://127.0.0.1:8000/api/auth/logout`

**Method:** POST

**Headers:**
```
Authorization: Bearer {TOKEN_DARI_LOGIN}
Accept: application/json
```

**Expected Success Response (200):**
```json
{
  "status": "success",
  "message": "Logout successful"
}
```

---

## ðŸ§ª Test Cases

### Test Case 1: Register User Baru
1. Gunakan endpoint REGISTER
2. Pastikan semua field required terisi
3. NIP harus unique (belum ada di database)
4. Password minimal 8 karakter
5. Simpan token yang didapat

### Test Case 2: Login dengan Seeded User
Gunakan salah satu akun berikut:

**Admin:**
```json
{
  "nip": "199001012020011001",
  "password": "password123"
}
```

**User Reguler:**
```json
{
  "nip": "199501012020011002",
  "password": "password123"
}
```

### Test Case 3: Get Profile
1. Login dulu untuk dapat token
2. Copy token
3. Gunakan endpoint GET PROFILE
4. Set Authorization header dengan token
5. Lihat data user yang login

### Test Case 4: Logout
1. Gunakan token yang sama
2. Hit endpoint LOGOUT
3. Token akan di-revoke
4. Coba akses profile lagi (harus error 401)

### Test Case 5: Presensi (Masuk & Pulang)
1. Login untuk dapat `token` dan set sebagai `Bearer Token` di Postman
2. Presensi Masuk (POST `/api/presensi/masuk`) — lakukan pada hari kerja antara `08:00`–`16:00` WIB
   - Opsi: tambahkan file `foto` pada Body (form-data) dengan key `foto` dan tipe `File`
   - Ekspektasi sukses: status `201`, `data` berisi record presensi, dan `foto_url` bila upload
3. Presensi Pulang (POST `/api/presensi/pulang`) — lakukan setelah `masuk` pada hari yang sama
   - Opsi: tambahkan file `foto` pada Body (form-data) jika ingin mengupload foto pulang
   - Ekspektasi sukses: status `200`, `data` berisi `waktu_pulang`, dan `foto_url` bila upload
4. Kasus negatif yang harus diuji: presensi di luar jam (sebelum 08:00 atau setelah 16:00), presensi pada Sabtu/Minggu, `pulang` tanpa `masuk`, mencoba `masuk` atau `pulang` dua kali pada hari yang sama

### Test Case 6: Face Verification (10 Foto)
1. Pastikan user login dan `is_face_verified` masih `false` (cek di response login/profile).
2. Kirim `POST /api/face/verify` dengan Body `form-data`:
  - Key `photos[]` diisi **10 file** gambar (wajib tepat 10)
  - Ulangi key `photos[]` untuk setiap file (total 10 baris)
3. Ekspektasi sukses: status `200`, `data.is_face_verified` menjadi `true`, `uploaded_files` = 10.
4. Kasus negatif yang perlu diuji:
  - Kirim kurang/lebih dari 10 file -> gagal validasi (size:10)
  - Akses saat `is_face_verified` sudah `true` -> gagal dengan pesan "Wajah sudah terverifikasi"


---

## âŒ Common Errors & Solutions

### Error 1: "The nama_lengkap field is required"
**Penyebab:** Field `nama_lengkap` tidak diisi  
**Solusi:** Tambahkan field `nama_lengkap` di request body

### Error 2: "The nip field is required"
**Penyebab:** Field `nip` tidak diisi  
**Solusi:** Tambahkan field `nip` di request body

### Error 3: "The nip has already been taken"
**Penyebab:** NIP sudah digunakan user lain  
**Solusi:** Gunakan NIP yang berbeda

### Error 4: "Unauthenticated"
**Penyebab:** Token tidak valid/expired/tidak ada  
**Solusi:** 
- Login ulang untuk dapat token baru
- Pastikan format Authorization header benar: `Bearer {token}`
- Cek token tidak ada typo atau spasi extra

### Error 5: "Invalid credentials"
**Penyebab:** NIP atau password salah  
**Solusi:** Cek kredensial atau gunakan seeded accounts. Login menggunakan NIP, bukan email

### Error 6: Connection refused / Unable to connect
**Penyebab:** Server Laravel tidak berjalan  
**Solusi:** Jalankan `php artisan serve` di terminal

---

## ðŸ“‹ Checklist Testing

- [ ] Server Laravel running (`php artisan serve`)
- [ ] Register user baru dengan field lengkap
- [ ] Verifikasi response register berisi semua field baru
- [ ] Login dengan user yang baru dibuat
- [ ] Simpan token dari response login
- [ ] Get profile dengan token (Authorization header)
- [ ] Verifikasi data profile sama dengan user yang login
- [ ] Logout dengan token
- [ ] Verifikasi token sudah tidak bisa digunakan

---

## ðŸ”‘ Seeded Accounts (untuk testing)

| Email | Password | NIP | Jabatan | Dept | Role |
|-------|----------|-----|---------|------|------|
| admin@example.com | password123 | 199001012020011001 | Administrator | IT | admin |
| john@example.com | password123 | 199501012020011002 | Staff IT | IT | user |
| jane@example.com | password123 | 199601012020012003 | Staff HR | HR | user |
| bob@example.com | password123 | 199701012020011004 | Staff Keuangan | Keuangan | user |
| alice@example.com | password123 | 199801012020012005 | Staff Marketing | Marketing | user |
| test@example.com | password123 | 199901012020011006 | Staff Testing | QA | user |

---

## ðŸ’¡ Tips Postman

1. **Simpan Request ke Collection**
   - Buat collection "Presensi API"
   - Simpan semua request di collection

2. **Gunakan Environment Variable**
   - Create environment "Local"
   - Variable `base_url`: `http://127.0.0.1:8000/api`
   - Variable `token`: (set setelah login)
   - Gunakan: `{{base_url}}/auth/login`

3. **Test Scripts**
   Tambahkan di tab "Tests" untuk auto-save token:
   ```javascript
   if (pm.response.code === 200) {
       var jsonData = pm.response.json();
       if (jsonData.data && jsonData.data.token) {
           pm.environment.set("token", jsonData.data.token);
       }
   }
   ```

4. **Pre-request Script**
   Auto-set authorization di collection level

---

## 📌 PRESENSI - Contoh Request & Postman (Form-Data)

- **Endpoint singkat**:
  - `POST /api/presensi/masuk` — Presensi masuk (clock in)
  - `POST /api/presensi/pulang` — Presensi pulang (clock out)
  - `GET /api/presensi/today` — Lihat presensi hari ini
  - `GET /api/presensi/history` — Riwayat presensi

- **Notes singkat**:
  - Semua endpoint presensi dilindungi: gunakan `Authorization: Bearer {token}`
  - `foto` adalah field **opsional** pada request `masuk` dan `pulang`. Gunakan `form-data` dan key `foto` (type: File).
  - Validasi: hanya hari **Senin–Jumat** dan jam **08:00–16:00 WIB**.

- **Cara cepat di Postman (form-data)**:
  1. Login dan simpan token di Environment (variable `token`).
  2. Buat request `POST {{base_url}}/presensi/masuk`.
  3. Pilih tab `Authorization` → `Bearer Token` → paste token.
  4. Pilih tab `Body` → `form-data` → tambahkan key `foto` (type: File) lalu pilih file gambar.
  5. Tekan `Send`.
  6. Untuk `pulang`, ulangi langkah di atas dengan endpoint `/presensi/pulang`.

- **Contoh `curl` (upload file)**:
```bash
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -F "foto=@/path/to/foto_masuk.jpg" \
  http://127.0.0.1:8000/api/presensi/masuk

curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -F "foto=@/path/to/foto_p ulang.jpg" \
  http://127.0.0.1:8000/api/presensi/pulang
```

- **Contoh sukses respons** (masuk dengan foto):
```json
{
  "success": true,
  "message": "Presensi masuk berhasil dicatat",
  "data": { /* presensi record */ },
  "foto_url": "http://your-app.test/storage/presensi/filename.jpg"
}
```

- **Contoh error respons yang perlu diuji**:
  - Jam di luar range:
```json
{ "success": false, "message": "Presensi hanya dapat dilakukan antara jam 08:00 - 16:00 WIB" }
```
  - Hari weekend:
```json
{ "success": false, "message": "Presensi hanya dapat dilakukan pada hari Senin hingga Jumat" }
```
  - Pulang tanpa masuk:
```json
{ "success": false, "message": "Anda belum melakukan presensi masuk hari ini" }
```

- **Catatan developer**:
  - Upload file disimpan pada disk `public` di folder `presensi` (lihat `storage/app/public/presensi`). Untuk mengakses via browser selama development jalankan:
```bash
php artisan storage:link
```

---

