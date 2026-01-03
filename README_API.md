# REST API Presensi - Laravel with Passport Authentication

REST API untuk sistem presensi dengan authentication menggunakan Laravel Passport (OAuth2).

## 🚀 Features

- ✅ User Registration with validation
- ✅ User Login with JWT Token
- ✅ User Logout
- ✅ Get User Profile (Protected route)
- ✅ Password Hashing (Bcrypt)
- ✅ Token-based Authentication (Laravel Passport)
- ✅ Token Expiration (24 hours)
- ✅ CORS Configuration
- ✅ Role-based System (user/admin)
- ✅ Input Validation
- ✅ Standardized JSON Response

## 📋 Requirements

- PHP >= 8.2
- Composer
- MySQL/MariaDB
- Laravel 11.x
- Laravel Passport

## 🔧 Installation

1. **Clone repository atau ekstrak project**
   ```bash
   cd c:\praktikum\PAM\restapi-presensi
   ```

2. **Install dependencies**
   ```bash
   composer install
   ```

3. **Setup environment file**
   ```bash
   cp .env.example .env
   ```
   
   Update database configuration di `.env`:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=restapi_presensi
   DB_USERNAME=root
   DB_PASSWORD=
   ```

4. **Generate application key**
   ```bash
   php artisan key:generate
   ```

5. **Run migrations**
   ```bash
   php artisan migrate
   ```

6. **Install Passport**
   ```bash
   php artisan passport:install
   ```

7. **Start development server**
   ```bash
   php artisan serve
   ```

Server akan berjalan di: `http://127.0.0.1:8000`

## 📚 API Documentation

### Base URL
```
http://127.0.0.1:8000/api
```

### Endpoints

#### 1. Register
**POST** `/api/auth/register`

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Response (201):**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user",
      "created_at": "2025-12-12T10:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

#### 2. Login
**POST** `/api/auth/login`

**Request Body:**
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

#### 3. Get Profile (Protected)
**GET** `/api/auth/profile`

**Headers:**
```
Authorization: Bearer {token}
Accept: application/json
```

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user",
      "created_at": "2025-12-12T10:00:00.000Z"
    }
  }
}
```

#### 4. Logout (Protected)
**POST** `/api/auth/logout`

**Headers:**
```
Authorization: Bearer {token}
Accept: application/json
```

**Response (200):**
```json
{
  "status": "success",
  "message": "Logout successful"
}
```

## 🧪 Testing

### Menggunakan cURL

**Register:**
```bash
curl -X POST http://127.0.0.1:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }'
```

**Login:**
```bash
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

**Get Profile:**
```bash
curl -X GET http://127.0.0.1:8000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Accept: application/json"
```

### Menggunakan REST Client (VS Code)

1. Install extension "REST Client" di VS Code
2. Buka file `api-test.http`
3. Klik "Send Request" pada setiap endpoint

### Menggunakan Postman

Import collection atau test secara manual sesuai dokumentasi di `API_DOCUMENTATION.md`

## 📁 Project Structure

```
restapi-presensi/
├── app/
│   ├── Http/
│   │   └── Controllers/
│   │       └── AuthController.php      # Authentication logic
│   ├── Models/
│   │   └── User.php                     # User model with Passport
│   └── Providers/
│       └── AppServiceProvider.php       # Passport configuration
├── config/
│   ├── auth.php                         # Auth guards configuration
│   ├── cors.php                         # CORS settings
│   └── passport.php                     # Passport configuration
├── database/
│   └── migrations/
│       └── 0001_01_01_000000_create_users_table.php
├── routes/
│   ├── api.php                          # API routes
│   └── web.php
├── API_DOCUMENTATION.md                 # Detailed API docs
├── api-test.http                        # REST Client test file
└── README.md                            # This file
```

## 🔒 Security Features

1. **Password Hashing**: Menggunakan Bcrypt
2. **JWT Token**: Via Laravel Passport OAuth2
3. **Token Expiration**: 
   - Access Token: 24 jam
   - Refresh Token: 30 hari
   - Personal Access Token: 6 bulan
4. **CORS**: Configured untuk API access
5. **Input Validation**: Semua input divalidasi
6. **Role-based Access**: User roles (user/admin)

## ⚙️ Configuration

### Token Expiration

Edit di `app/Providers/AppServiceProvider.php`:
```php
Passport::tokensExpireIn(now()->addHours(24));
Passport::refreshTokensExpireIn(now()->addDays(30));
Passport::personalAccessTokensExpireIn(now()->addMonths(6));
```

### CORS Settings

Edit di `config/cors.php`:
```php
'allowed_origins' => ['*'],  // Change in production
'allowed_methods' => ['*'],
'allowed_headers' => ['*'],
```

## 🗄️ Database Schema

### Users Table
| Column | Type | Description |
|--------|------|-------------|
| id | bigint | Primary key |
| name | string | User's full name |
| email | string | Unique email |
| password | string | Hashed password |
| role | enum | 'user' or 'admin' |
| created_at | timestamp | Registration date |
| updated_at | timestamp | Last update |

## 📝 Validation Rules

### Register:
- `name`: required, string, min 3 characters
- `email`: required, valid email, unique
- `password`: required, min 8 characters
- `password_confirmation`: required, must match

### Login:
- `email`: required, valid email
- `password`: required

## 🐛 Troubleshooting

**Error: "Unauthenticated"**
- Pastikan token valid dan belum expired
- Pastikan menggunakan header: `Authorization: Bearer {token}`

**Error: "The email has already been taken"**
- Email sudah terdaftar, gunakan email lain

**Error: "Invalid email or password"**
- Kredensial login salah

**Database connection error**
- Pastikan MySQL running
- Check konfigurasi database di `.env`

## 👨‍💻 Development

**Run server:**
```bash
php artisan serve
```

**Clear cache:**
```bash
php artisan cache:clear
php artisan config:clear
php artisan route:clear
```

**Database reset:**
```bash
php artisan migrate:refresh
```

## 📄 License

Open source project for educational purposes.

## 🤝 Contributing

Feel free to submit issues and pull requests.

## 📧 Contact

For questions and support, please create an issue in the repository.

---

**Status:** ✅ Development Server Running on http://127.0.0.1:8000

**Last Updated:** December 12, 2025
