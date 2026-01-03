# REST API Documentation - Authentication

Base URL: `http://127.0.0.1:8000/api`

## Authentication Endpoints

### 1. Register User
**Endpoint:** `POST /api/auth/register`

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Success Response (201 Created):**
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

**Error Response (400 Bad Request):**
```json
{
  "status": "error",
  "message": "Validation failed",
  "errors": {
    "email": ["The email has already been taken."],
    "password": ["The password field confirmation does not match."]
  }
}
```

**cURL Example:**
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

---

### 2. Login User
**Endpoint:** `POST /api/auth/login`

**Request Body:**
```json
{
  "email": "john@example.com",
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
      "name": "John Doe",
      "email": "john@example.com",
      "role": "user"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Error Response (401 Unauthorized):**
```json
{
  "status": "error",
  "message": "Invalid email or password"
}
```

**cURL Example:**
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

### 3. Get User Profile
**Endpoint:** `GET /api/auth/profile`

**Headers:**
```
Authorization: Bearer {your_token_here}
Accept: application/json
```

**Success Response (200 OK):**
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

**Error Response (401 Unauthorized):**
```json
{
  "message": "Unauthenticated."
}
```

**cURL Example:**
```bash
curl -X GET http://127.0.0.1:8000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Accept: application/json"
```

---

### 4. Logout User
**Endpoint:** `POST /api/auth/logout`

**Headers:**
```
Authorization: Bearer {your_token_here}
Accept: application/json
```

**Success Response (200 OK):**
```json
{
  "status": "success",
  "message": "Logout successful"
}
```

**Error Response (401 Unauthorized):**
```json
{
  "message": "Unauthenticated."
}
```

**cURL Example:**
```bash
curl -X POST http://127.0.0.1:8000/api/auth/logout \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Accept: application/json"
```

---

## Validation Rules

### Register:
- `name`: required, string, minimum 3 characters
- `email`: required, valid email format, must be unique
- `password`: required, minimum 8 characters
- `password_confirmation`: required, must match password field

### Login:
- `email`: required, valid email format
- `password`: required

---

## Security Features Implemented

✅ **Password Hashing** - Using bcrypt (Laravel default)
✅ **JWT Token via Passport** - OAuth2 authentication
✅ **Token Expiration** - Set to 24 hours (configurable)
✅ **CORS Configuration** - Configured for API access
✅ **Role-based System** - User roles (user/admin)

---

## Token Configuration

Token expiration times are configured in `app/Providers/AppServiceProvider.php`:
- Access Token: 24 hours
- Refresh Token: 30 days
- Personal Access Token: 6 months

---

## Testing with Postman

1. **Register a new user:**
   - Method: POST
   - URL: http://127.0.0.1:8000/api/auth/register
   - Body (raw JSON):
     ```json
     {
       "name": "Test User",
       "email": "test@example.com",
       "password": "password123",
       "password_confirmation": "password123"
     }
     ```

2. **Login:**
   - Method: POST
   - URL: http://127.0.0.1:8000/api/auth/login
   - Body (raw JSON):
     ```json
     {
       "email": "test@example.com",
       "password": "password123"
     }
     ```
   - Copy the token from response

3. **Get Profile:**
   - Method: GET
   - URL: http://127.0.0.1:8000/api/auth/profile
   - Headers:
     - Authorization: Bearer {paste_your_token}
     - Accept: application/json

4. **Logout:**
   - Method: POST
   - URL: http://127.0.0.1:8000/api/auth/logout
   - Headers:
     - Authorization: Bearer {paste_your_token}
     - Accept: application/json

---

## Database Structure

### Users Table:
- id (bigint, primary key)
- name (string)
- email (string, unique)
- email_verified_at (timestamp, nullable)
- password (string, hashed)
- role (enum: 'user', 'admin', default: 'user')
- remember_token (string, nullable)
- created_at (timestamp)
- updated_at (timestamp)

---

## Error Handling

All API responses follow this format:

**Success:**
```json
{
  "status": "success",
  "message": "Operation successful",
  "data": { ... }
}
```

**Error:**
```json
{
  "status": "error",
  "message": "Error message",
  "errors": { ... }  // Optional, for validation errors
}
```

---

## Notes

- Server is running on: http://127.0.0.1:8000
- All API endpoints are prefixed with `/api`
- Protected routes require Bearer token in Authorization header
- Tokens are automatically stored in `oauth_access_tokens` table
- CORS is configured to accept requests from any origin (change in production)
