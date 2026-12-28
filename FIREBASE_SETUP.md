# Panduan Setup Firebase (Spark Plan Gratis) & Alarm — OrdinaApp

OrdinaApp dibangun dengan arsitektur **Hybrid**:
- **Tanpa Firebase (`google-services.json`):** Aplikasi langsung bisa dipakai 100% secara offline dengan penyimpanan lokal (`SharedPreferences`) dan **Alarm Native** tetap berjalan penuh.
- **Dengan Firebase:** Login Google, Login Email/Password, dan sinkronisasi **Cloud Firestore** aktif otomatis tanpa mengubah kode Dart.

---

## 1. Buat Project Firebase (Gratis / Spark Plan)

1. Buka [Firebase Console](https://console.firebase.google.com/) dan buat project baru (misal `ordina-app`).
2. Pastikan paketnya **Spark Plan (Gratis, tanpa kartu kredit)**.
3. Buka menu **Build → Authentication → Get started**:
   - Aktifkan **Google** (isi email dukungan project).
   - Aktifkan **Email/Password** (opsional jika ingin login email juga).
4. Buka menu **Build → Firestore Database → Create database**:
   - Pilih lokasi terdekat (misal `asia-southeast2` Jakarta / `asia-southeast1` Singapore).
   - Pasang **Security Rules** berikut agar setiap user hanya bisa mengakses datanya sendiri:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## 2. Hubungkan Android (`com.ordina.app`)

1. Di Firebase Console → **Project Settings → Add App → Android**:
   - **Android package name:** `com.ordina.app`
   - **App nickname:** `OrdinaApp`
2. **Wajib untuk Login Google:** Masukkan **SHA-1** & **SHA-256** debug keystore kamu. Jalankan di laptop/PC kamu:
   ```bash
   cd android
   ./gradlew signingReport
   ```
   Salin nilai `SHA1` dan `SHA-256` dari bagian `Variant: debug`, lalu tempel di Firebase Console.
3. Download **`google-services.json`** dan letakkan di:
   ```text
   android/app/google-services.json
   ```
   > `android/app/build.gradle.kts` sudah dikonfigurasi otomatis untuk mendeteksi `google-services.json`!

---

## 3. Hubungkan iOS (Opsional)

1. Di Firebase Console → **Add App → iOS**, masukkan Bundle ID: `com.ordina.app`.
2. Download `GoogleService-Info.plist` dan letakkan di `ios/Runner/GoogleService-Info.plist`.
3. Tambahkan `REVERSED_CLIENT_ID` dari file plist tersebut ke `CFBundleURLTypes` di `ios/Runner/Info.plist`.

---

## 4. Tips Alarm di Android (Xiaomi / Oppo / Vivo / Samsung)

OrdinaApp sudah menambahkan izin `SCHEDULE_EXACT_ALARM`, `USE_FULL_SCREEN_INTENT`, `WAKE_LOCK`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, serta `showWhenLocked="true"` dan `turnScreenOn="true"`.

Agar alarm tetap berbunyi walau layar mati atau aplikasi ditutup di HP Android:
1. Izinkan **Notifikasi** dan **Alarm & Pengingat (Alarms & reminders)** saat pertama kali diminta.
2. Matikan pembatasan baterai (*Battery Optimization → Unrestricted / Tanpa Pembatasan*) untuk **OrdinaApp** di Pengaturan HP.
3. Kamu bisa langsung mencoba tampilan & bunyi alarm lewat menu **Pengaturan → Uji Alarm Pengingat** atau dari halaman **Detail Tugas → Uji Alarm Sekarang**.
