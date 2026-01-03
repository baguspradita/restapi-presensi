# Database Seeders - User Accounts

## 📊 Seeded Users

Database telah di-seed dengan 6 user accounts untuk testing:

### 1. Admin Account
```
Email: admin@example.com
Password: password123
Role: admin
Name: Admin User
```

### 2. Regular Users

#### User 1
```
Email: john@example.com
Password: password123
Role: user
Name: John Doe
```

#### User 2
```
Email: jane@example.com
Password: password123
Role: user
Name: Jane Smith
```

#### User 3
```
Email: bob@example.com
Password: password123
Role: user
Name: Bob Johnson
```

#### User 4
```
Email: alice@example.com
Password: password123
Role: user
Name: Alice Williams
```

#### User 5 (Test Account)
```
Email: test@example.com
Password: password123
Role: user
Name: Test User
```

---

## 🚀 Cara Menjalankan Seeders

### Run All Seeders
```bash
php artisan db:seed
```

### Run Specific Seeder
```bash
php artisan db:seed --class=UserSeeder
```

### Fresh Migration + Seed
```bash
php artisan migrate:fresh --seed
```

### Refresh Migration + Seed
```bash
php artisan migrate:refresh --seed
```

---

## 🧪 Testing dengan Seeded Accounts

### Login sebagai Admin
```bash
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "email": "admin@example.com",
    "password": "password123"
  }'
```

### Login sebagai User
```bash
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

---

## 📝 File Locations

- **UserSeeder**: `database/seeders/UserSeeder.php`
- **DatabaseSeeder**: `database/seeders/DatabaseSeeder.php`

---

## 🔧 Customization

Untuk menambah atau mengubah seeded users, edit file:
```
database/seeders/UserSeeder.php
```

Contoh menambah user baru:
```php
User::create([
    'name' => 'Your Name',
    'email' => 'your@example.com',
    'password' => Hash::make('yourpassword'),
    'role' => 'user', // atau 'admin'
]);
```

---

## ⚠️ Important Notes

1. **Password Default**: Semua user menggunakan password: `password123`
2. **Production**: Jangan gunakan seeder ini di production!
3. **Security**: Ganti semua password default sebelum deploy
4. **Email Unique**: Email harus unique, tidak boleh duplikat

---

## 🔄 Reset Database

Jika ingin reset database dan seed ulang:

```bash
# Drop all tables, migrate, and seed
php artisan migrate:fresh --seed

# Atau step by step:
php artisan migrate:refresh
php artisan db:seed
```

---

## ✅ Verification

Cek jumlah users yang ter-seed:
```bash
php artisan tinker
>>> User::count()
>>> User::all()
>>> User::where('role', 'admin')->get()
```

Atau via API:
```bash
# Login dulu untuk dapat token
curl -X POST http://127.0.0.1:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'

# Kemudian get profile
curl -X GET http://127.0.0.1:8000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

**Total Users Seeded: 6** (1 Admin + 5 Regular Users)
