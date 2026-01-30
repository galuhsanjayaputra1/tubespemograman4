# 🚀 Quick Start Guide - E-Voting Application

## ⚡ Panduan Cepat Menjalankan Aplikasi

### 📋 Prerequisites
Pastikan sudah terinstall:
- ✅ Node.js (v14 atau lebih baru)
- ✅ MySQL (v5.7 atau lebih baru)
- ✅ Flutter SDK (v3.0 atau lebih baru)

---

## 1️⃣ Setup Backend (Node.js/Express)

### A. Install Dependencies
```bash
cd backend
npm install
```

### B. Setup Database MySQL

**Buka MySQL:**
```bash
mysql -u root -p
```

**Buat Database:**
```sql
CREATE DATABASE evoting_db;
EXIT;
```

**Import Schema:**
```bash
mysql -u root -p evoting_db < database/schema.sql
```

### C. Konfigurasi Environment

**Copy file environment:**
```bash
copy .env.example .env
```

**Edit `.env` file** (buka dengan text editor):
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=[isi_password_mysql_anda]
DB_NAME=evoting_db
DB_PORT=3306

JWT_SECRET=rahasia_jwt_yang_aman
JWT_EXPIRES_IN=24h

PORT=3000
```

> ⚠️ **PENTING**: Ganti `DB_PASSWORD` dengan password MySQL Anda!

### D. Start Backend Server
```bash
npm start
```

✅ **Backend berjalan di: http://localhost:3000**

**Cek apakah server berjalan:**
- Buka browser: `http://localhost:3000`
- Seharusnya tampil pesan dari server

---

## 2️⃣ Setup Frontend (Flutter)

### A. Install Dependencies
```bash
# Kembali ke root project
cd ..

flutter pub get
```

### B. Verify API Configuration

File `lib/constants/app_constants.dart` sudah dikonfigurasi:
```dart
// Web: localhost:3000
// Android Emulator: 10.0.2.2:3000
```

### C. Run Flutter App

**Untuk Android Emulator:**
```bash
flutter run
```

**Untuk Chrome/Web:**
```bash
flutter run -d chrome
```

---

## 3️⃣ Testing Aplikasi

### Login Credentials Default

**Admin:**
- Username: `admin`
- Password: `admin123`

**User:**
- Username: `user1`
- Password: `user123`

### Test Flow

1. **Buka aplikasi** → Akan muncul Splash Screen
2. **Login sebagai Admin** → Test CRUD voting
3. **Logout** → Register user baru
4. **Login dengan user baru** → Test voting

---

## 🔧 Troubleshooting

### ❌ Backend Error: "Cannot connect to database"
**Solusi:**
1. Cek MySQL service sudah berjalan
2. Verifikasi `DB_PASSWORD` di file `.env`
3. Test koneksi: `mysql -u root -p`

### ❌ Flutter Error: "Failed to fetch" / "Network error"
**Solusi:**
1. Pastikan backend sudah running (`npm start`)
2. Cek backend di browser: `http://localhost:3000`
3. Untuk Android emulator, pastikan menggunakan `10.0.2.2:3000`

### ❌ Backend Error: "JWT_SECRET is not defined"
**Solusi:**
1. Pastikan file `.env` ada di folder `backend/`
2. Restart backend server setelah edit `.env`

### ❌ Database Error: "Table doesn't exist"
**Solusi:**
1. Import ulang schema: `mysql -u root -p evoting_db < database/schema.sql`
2. Pastikan database `evoting_db` sudah dibuat

---

## 📱 Platform-Specific Notes

### Android Emulator
- Base URL otomatis: `http://10.0.2.2:3000/api`
- Hot reload berfungsi normal

### Web (Chrome)
- Base URL otomatis: `http://localhost:3000/api`
- Pastikan CORS enabled di backend (sudah di-setup)

### iOS Simulator
- Base URL: `http://localhost:3000/api`
- Mungkin perlu allow network permission

---

## ✅ Checklist Koneksi

- [ ] MySQL service running
- [ ] Database `evoting_db` created
- [ ] Schema imported successfully
- [ ] File `.env` exists and configured
- [ ] Backend running on port 3000
- [ ] `http://localhost:3000` accessible in browser
- [ ] Flutter dependencies installed (`flutter pub get`)
- [ ] Flutter app can connect to backend

---

## 🎯 Next Steps

Setelah semua running:

1. **Admin Flow:**
   - Login sebagai admin
   - Buat voting baru
   - Tambah opsi voting
   - Buka voting

2. **User Flow:**
   - Register user baru / Login user existing
   - Lihat voting tersedia
   - Vote untuk opsi
   - Lihat hasil

---

## 📞 Need Help?

Jika masih ada error:
1. Screenshot error message
2. Copy console output (backend & flutter)
3. Share untuk debugging lebih lanjut

**Happy Voting! 🗳️**
