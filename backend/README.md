# Kelas Pintar Backend API

Backend API untuk aplikasi Kelas Pintar yang dibangun dengan Laravel dan Laravel Sanctum untuk autentikasi.

## Setup

1. Copy `.env.example` ke `.env` dan sesuaikan konfigurasi database
2. Jalankan migrasi: `php artisan migrate`
3. Jalankan seeder: `php artisan db:seed`
4. Jalankan server: `php artisan serve`

## API Endpoints

### Authentication
- `POST /api/login` - Login user
- `POST /api/logout` - Logout user (authenticated)
- `GET /api/user` - Get authenticated user (authenticated)

### Lessons
- `GET /api/lessons` - Get all lessons (authenticated)
- `GET /api/lessons/{id}` - Get specific lesson (authenticated)
- `GET /api/lessons/recommended` - Get recommended lessons (authenticated)
- `POST /api/lessons/{lessonId}/complete` - Complete a lesson (authenticated)
- `POST /api/user/preferences` - Update user preferences (authenticated)

## Sample User
- Email: test@example.com
- Password: password