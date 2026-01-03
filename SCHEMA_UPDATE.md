# Update Schema Users Table

## ✅ Perubahan yang Telah Dilakukan

### 1. Migration - Users Table
File: `database/migrations/0001_01_01_000000_create_users_table.php`

**Field baru yang ditambahkan:**
- `nama_lengkap` (string) - Nama lengkap user
- `nip` (string, unique) - Nomor Induk Pegawai
- `no_tlpn` (string, nullable) - Nomor telepon
- `jabatan` (string, nullable) - Jabatan pegawai
- `departemen` (string, nullable) - Departemen/divisi

**Schema lengkap:**
```php
Schema::create('users', function (Blueprint $table) {
    $table->id();
    $table->string('name');
    $table->string('nama_lengkap');
    $table->string('nip')->unique();
    $table->string('email')->unique();
    $table->timestamp('email_verified_at')->nullable();
    $table->string('password');
    $table->string('no_tlpn')->nullable();
    $table->string('jabatan')->nullable();
    $table->string('departemen')->nullable();
    $table->enum('role', ['user', 'admin'])->default('user');
    $table->rememberToken();
    $table->timestamps();
});
```

### 2. Model User
File: `app/Models/User.php`

**Fillable fields updated:**
```php
protected $fillable = [
    'name',
    'nama_lengkap',
    'nip',
    'email',
    'password',
    'no_tlpn',
    'jabatan',
    'departemen',
    'role',
];
```

### 3. AuthController
File: `app/Http/Controllers/AuthController.php`

**Register validation updated:**
```php
$validator = Validator::make($request->all(), [
    'name' => 'required|string|min:3',
    'nama_lengkap' => 'required|string|min:3',
    'nip' => 'required|string|unique:users,nip',
    'email' => 'required|email|unique:users,email',
    'password' => ['required', 'confirmed', Password::min(8)],
    'no_tlpn' => 'nullable|string',
    'jabatan' => 'nullable|string',
    'departemen' => 'nullable|string',
]);
```

**Response format updated:**
Semua endpoint (register, login, profile) sekarang mengembalikan field lengkap.

### 4. UserSeeder
File: `database/seeders/UserSeeder.php`

**Updated with complete data:**

| Name | Email | NIP | Jabatan | Departemen | Role |
|------|-------|-----|---------|------------|------|
| Admin User | admin@example.com | 199001012020011001 | Administrator | IT | admin |
| John Doe | john@example.com | 199501012020011002 | Staff IT | IT | user |
| Jane Smith | jane@example.com | 199601012020012003 | Staff HR | HR | user |
| Bob Johnson | bob@example.com | 199701012020011004 | Staff Keuangan | Keuangan | user |
| Alice Williams | alice@example.com | 199801012020012005 | Staff Marketing | Marketing | user |
| Test User | test@example.com | 199901012020011006 | Staff Testing | QA | user |

---

## 📝 API Endpoint Updates

### Register (POST /api/auth/register)

**Request Body (Updated):**
```json
{
  "name": "John Doe",
  "nama_lengkap": "John Michael Doe",
  "nip": "199001012020011001",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "no_tlpn": "081234567890",
  "jabatan": "Staff IT",
  "departemen": "IT"
}
```

**Response (Success - 201):**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "nama_lengkap": "John Michael Doe",
      "nip": "199001012020011001",
      "email": "john@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Staff IT",
      "departemen": "IT",
      "role": "user",
      "created_at": "2025-12-12T10:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Login (POST /api/auth/login)

**Request Body (Unchanged):**
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

**Response (Success - 200):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "nama_lengkap": "John Michael Doe",
      "nip": "199001012020011001",
      "email": "john@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Staff IT",
      "departemen": "IT",
      "role": "user"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Get Profile (GET /api/auth/profile)

**Response (Success - 200):**
```json
{
  "status": "success",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "nama_lengkap": "John Michael Doe",
      "nip": "199001012020011001",
      "email": "john@example.com",
      "no_tlpn": "081234567890",
      "jabatan": "Staff IT",
      "departemen": "IT",
      "role": "user",
      "created_at": "2025-12-12T10:00:00.000Z"
    }
  }
}
```

---

## 🔄 Migration Refresh

Database sudah di-refresh dan di-seed:
```bash
php artisan migrate:refresh --seed
```

**Status:** ✅ Completed

---

## 📋 Validation Rules

### Register Endpoint

| Field | Rules | Required |
|-------|-------|----------|
| name | string, min:3 | Yes |
| nama_lengkap | string, min:3 | Yes |
| nip | string, unique | Yes |
| email | email, unique | Yes |
| password | min:8, confirmed | Yes |
| no_tlpn | string | No (nullable) |
| jabatan | string | No (nullable) |
| departemen | string | No (nullable) |

### Error Responses

**Duplicate NIP:**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": {
    "nip": ["The nip has already been taken."]
  }
}
```

**Duplicate Email:**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": {
    "email": ["The email has already been taken."]
  }
}
```

---

## 🧪 Testing

### Test Register dengan Field Baru
```bash
curl -X POST http://127.0.0.1:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "name": "New User",
    "nama_lengkap": "New User Full Name",
    "nip": "200001012020011007",
    "email": "newuser@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "no_tlpn": "081234567896",
    "jabatan": "Staff",
    "departemen": "General"
  }'
```

### Test Login dengan Seeded User
```bash
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "password123"
  }'
```

---

## 🔑 Seeded Accounts untuk Testing

**Admin:**
- Email: admin@example.com
- Password: password123
- NIP: 199001012020011001

**User Reguler:**
- john@example.com (Password: password123, NIP: 199501012020011002)
- jane@example.com (Password: password123, NIP: 199601012020012003)
- bob@example.com (Password: password123, NIP: 199701012020011004)
- alice@example.com (Password: password123, NIP: 199801012020012005)
- test@example.com (Password: password123, NIP: 199901012020011006)

---

## ✅ Checklist

- [x] Migration updated dengan field baru
- [x] Model User updated (fillable)
- [x] AuthController validation updated
- [x] AuthController response updated (register, login, profile)
- [x] UserSeeder updated dengan data lengkap
- [x] Database di-refresh dan di-seed
- [x] Server running on http://127.0.0.1:8000

---

**Last Updated:** December 12, 2025
