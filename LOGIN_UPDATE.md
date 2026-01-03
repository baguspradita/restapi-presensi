# UPDATE: Login Menggunakan NIP

## ✅ Perubahan yang Dilakukan

Login sekarang menggunakan **NIP** (Nomor Induk Pegawai) sebagai pengganti email.

---

## 📝 Endpoint Login (UPDATED)

### **POST /api/auth/login**

**Request Body (BARU):**
```json
{
  "nip": "199001012020011001",
  "password": "password123"
}
```

**Success Response (200 OK):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "name": "Admin User",
      "nama_lengkap": "Administrator System",
      "nip": "199001012020011001",
      "email": "admin@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Administrator",
      "departemen": "IT",
      "role": "admin"
    },
    "token": "eyJ0eXAiOiJKV1QiLCJhbGc..."
  }
}
```

**Error Response (401 Unauthorized):**
```json
{
  "status": "error",
  "message": "Invalid NIP or password"
}
```

**Validation Error (400 Bad Request):**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": {
    "nip": ["The nip field is required."]
  }
}
```

---

## 🧪 Testing dengan Postman

### Login Request:
- **Method:** POST
- **URL:** `http://127.0.0.1:8000/api/auth/login`
- **Headers:**
  - `Content-Type: application/json`
  - `Accept: application/json`
- **Body (raw JSON):**
```json
{
  "nip": "199001012020011001",
  "password": "password123"
}
```

---

## 🔑 NIP untuk Testing

| Nama | NIP | Password | Role |
|------|-----|----------|------|
| Admin User | 199001012020011001 | password123 | admin |
| John Doe | 199501012020011002 | password123 | user |
| Jane Smith | 199601012020012003 | password123 | user |
| Bob Johnson | 199701012020011004 | password123 | user |
| Alice Williams | 199801012020012005 | password123 | user |
| Test User | 199901012020011006 | password123 | user |

---

## 📋 Validation Rules (Login)

| Field | Rules | Required |
|-------|-------|----------|
| nip | string | Yes |
| password | string | Yes |

---

## 🔄 Perubahan di File

### 1. **AuthController.php**
- Login sekarang menerima `nip` bukan `email`
- Validation rule berubah dari `email: required|email` menjadi `nip: required|string`
- Auth::attempt() menggunakan `nip` dan `password`
- Error message: "Invalid NIP or password"

### 2. **User.php (Model)**
- Menambahkan method `getAuthIdentifierName()` return `'nip'`
- Menambahkan method `username()` return `'nip'`

---

## 💡 Contoh cURL

```bash
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "nip": "199001012020011001",
    "password": "password123"
  }'
```

---

## ⚠️ Catatan Penting

1. **Email masih tersimpan di database** dan tetap bisa digunakan untuk keperluan lain
2. **NIP adalah unique identifier** untuk login
3. Endpoint **Register** tetap membutuhkan email dan NIP
4. Endpoint **Profile** dan **Logout** tidak berubah

---

**Last Updated:** December 12, 2025
