# 🔥 Setup Firebase untuk Flutter - UMKAS App

## 📋 Daftar Isi
1. [Persiapan Firebase Console](#1-persiapan-firebase-console)
2. [Setup Android](#2-setup-android)
3. [Install Dependencies](#3-install-dependencies)
4. [Konfigurasi Firestore Database](#4-konfigurasi-firestore-database)
5. [Konfigurasi Authentication](#5-konfigurasi-authentication)
6. [Testing](#6-testing)

---

## 1. Persiapan Firebase Console

### 1.1 Buat Project Firebase
1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Klik **"Add project"** atau **"Tambahkan project"**
3. Masukkan nama project: `UMKAS` (atau nama lain sesuai keinginan)
4. *(Opsional)* Enable Google Analytics
5. Klik **"Create project"**

### 1.2 Tambahkan Android App
1. Di dashboard Firebase, klik icon **Android**
2. Masukkan **Android package name**: 
   - Buka file: `android/app/build.gradle.kts`
   - Cari baris: `namespace = "com.example.myapp"` atau `applicationId`
   - Gunakan nilai tersebut (contoh: `com.example.myapp`)
3. *(Opsional)* App nickname: `UMKAS Android`
4. *(Opsional)* Debug signing certificate SHA-1 (untuk Google Sign-In di masa depan)
5. Klik **"Register app"**

---

## 2. Setup Android

### 2.1 Download google-services.json
1. Setelah register app, download file **`google-services.json`**
2. Pindahkan file tersebut ke: **`android/app/google-services.json`**

### 2.2 Konfigurasi Gradle

#### File: `android/build.gradle.kts`
Tambahkan plugin Google Services di bagian atas:

```kotlin
plugins {
    id("com.android.application") version "8.1.0" apply false
    id("org.jetbrains.kotlin.android") version "1.8.0" apply false
    id("com.google.gms.google-services") version "4.4.0" apply false // TAMBAHKAN INI
}
```

#### File: `android/app/build.gradle.kts`
Tambahkan plugin di akhir file:

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services") // TAMBAHKAN INI
}

android {
    namespace = "com.example.myapp"
    compileSdk = 34
    
    defaultConfig {
        applicationId = "com.example.myapp"
        minSdk = 21  // Firebase membutuhkan minimum API 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true // TAMBAHKAN jika ada error MultiDex
    }
    // ... konfigurasi lainnya
}

dependencies {
    // ... dependencies lain
    implementation(platform("com.google.firebase:firebase-bom:33.6.0"))
}
```

### 2.3 Verifikasi Package Name
Pastikan package name sama di semua file:

#### File: `android/app/src/main/AndroidManifest.xml`
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.myapp">  <!-- PASTIKAN SAMA -->
```

#### File: `android/app/src/main/kotlin/com/example/myapp/MainActivity.kt`
```kotlin
package com.example.myapp  // PASTIKAN SAMA

import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
}
```

---

## 3. Install Dependencies

### 3.1 Jalankan Flutter Pub Get
```bash
flutter pub get
```

### 3.2 Clean dan Rebuild
```bash
flutter clean
flutter pub get
cd android
./gradlew clean
cd ..
flutter build apk --debug
```

---

## 4. Konfigurasi Firestore Database

### 4.1 Create Firestore Database
1. Di Firebase Console, pilih menu **"Firestore Database"**
2. Klik **"Create database"**
3. Pilih **"Start in test mode"** (untuk development)
4. Pilih lokasi server: **asia-southeast1** (Singapore) atau **asia-southeast2** (Jakarta)
5. Klik **"Enable"**

### 4.2 Atur Security Rules (Development)
Di tab **"Rules"**, gunakan rules ini untuk development:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products collection
    match /products/{productId} {
      allow read, write: if request.auth != null && 
                           resource.data.userId == request.auth.uid;
    }
    
    // Transactions collection
    match /transactions/{transactionId} {
      allow read, write: if request.auth != null && 
                           resource.data.userId == request.auth.uid;
    }
  }
}
```

### 4.3 Buat Indexes (Jika Diperlukan)
Jika mendapat error tentang index, Firebase akan memberikan link otomatis untuk membuat index.

---

## 5. Konfigurasi Authentication

### 5.1 Enable Email/Password Authentication
1. Di Firebase Console, pilih menu **"Authentication"**
2. Klik tab **"Sign-in method"**
3. Klik **"Email/Password"**
4. Enable toggle **"Email/Password"**
5. Klik **"Save"**

---

## 6. Testing

### 6.1 Jalankan Aplikasi
```bash
flutter run
```

### 6.2 Test Register
1. Buka aplikasi
2. Klik "Register" atau "Daftar"
3. Isi form registrasi:
   - Nama: Test User
   - Email: test@example.com
   - Password: test123456
   - Phone: 08123456789
4. Klik "Daftar"

### 6.3 Verifikasi di Firebase Console

#### Authentication
1. Buka **Authentication** > **Users**
2. Pastikan user baru muncul dengan email yang didaftarkan

#### Firestore
1. Buka **Firestore Database**
2. Cek collection `users`
3. Pastikan ada document dengan data user yang baru dibuat

### 6.4 Test Login
1. Logout dari aplikasi
2. Login dengan credentials yang sama:
   - Email: test@example.com
   - Password: test123456
3. Pastikan berhasil masuk ke home screen

### 6.5 Test CRUD Operations
1. **Products**: Tambah, edit, hapus produk
2. **Transactions**: Tambah transaksi income/expense
3. **Dashboard**: Lihat statistik dan grafik

---

## 🚨 Troubleshooting

### Error: "No Firebase App has been created"
**Solusi:**
- Pastikan `Firebase.initializeApp()` dipanggil di `main.dart`
- Pastikan file `google-services.json` ada di `android/app/`

### Error: "Unresolved reference: FirebaseApp"
**Solusi:**
```bash
flutter clean
flutter pub get
cd android
./gradlew clean
./gradlew build
cd ..
flutter run
```

### Error: "Execution failed for task ':app:processDebugGoogleServices'"
**Solusi:**
- Periksa kembali file `google-services.json`
- Pastikan package name di `google-services.json` sama dengan `applicationId` di `build.gradle.kts`

### Error: "PERMISSION_DENIED: Missing or insufficient permissions"
**Solusi:**
- Cek Firestore Security Rules
- Pastikan user sudah login (authenticated)
- Pastikan rules mengizinkan operasi yang dilakukan

### Error MultiDex
**Solusi:** Tambahkan di `android/app/build.gradle.kts`:
```kotlin
defaultConfig {
    // ...
    multiDexEnabled = true
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
```

---

## 📦 Struktur Data Firestore

### Collection: users
```json
{
  "uid": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Collection: products
```json
{
  "userId": "string",
  "name": "string",
  "price": "number",
  "stock": "number",
  "category": "string",
  "description": "string (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Collection: transactions
```json
{
  "userId": "string",
  "type": "income | expense",
  "amount": "number",
  "category": "string",
  "description": "string (optional)",
  "date": "timestamp",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

---

## 🎯 Next Steps

1. ✅ Hapus folder `backend/` (tidak dibutuhkan lagi)
2. ✅ Hapus file `lib/services/api_service.dart`
3. ✅ Update Security Rules untuk production
4. ✅ Setup Firebase Analytics (optional)
5. ✅ Setup Crashlytics untuk monitoring (optional)
6. ✅ Implement offline persistence (optional)

---

## 📚 Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
- [Firebase Console](https://console.firebase.google.com/)

---

**Selamat! Aplikasi Anda sekarang menggunakan Firebase! 🎉**
