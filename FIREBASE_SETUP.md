# Panduan Setup Firebase untuk Aplikasi Kontak

## Langkah-langkah Setup Firebase

### Cara 1: Menggunakan FlutterFire CLI (Direkomendasikan)

#### 1. Install Firebase Tools
Buka terminal/PowerShell dan jalankan:
```bash
npm install -g firebase-tools
```

#### 2. Login ke Firebase
```bash
firebase login
```
Browser akan terbuka untuk login dengan akun Google Anda.

#### 3. Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

#### 4. Jalankan FlutterFire Configure
Di direktori project, jalankan:
```bash
flutterfire configure
```

Ikuti instruksi:
- Pilih project Firebase yang sudah dibuat (atau buat yang baru)
- Pilih platform yang ingin didukung (Android, iOS, Web, dll)
- File `firebase_options.dart` akan di-generate otomatis

---

### Cara 2: Manual Setup (Jika FlutterFire CLI tidak bisa digunakan)

#### Untuk Android:

1. **Buat Project di Firebase Console**
   - Buka https://console.firebase.google.com/
   - Klik "Add project"
   - Beri nama project (misal: "aplikasi-kontak")
   - Ikuti wizard hingga selesai

2. **Setup Firestore Database**
   - Di Firebase Console, klik "Firestore Database"
   - Klik "Create database"
   - Pilih "Start in test mode"
   - Pilih lokasi (asia-southeast2 untuk Indonesia)

3. **Tambahkan Android App**
   - Di Firebase Console, klik icon Android
   - Masukkan package name: `com.example.uas` (sesuaikan dengan `android/app/src/main/AndroidManifest.xml`)
   - Download file `google-services.json`
   - Letakkan file tersebut di `android/app/google-services.json`

4. **Update build.gradle**
   
   File: `android/build.gradle.kts`
   Tambahkan di dependencies:
   ```kotlin
   classpath("com.google.gms:google-services:4.4.0")
   ```

   File: `android/app/build.gradle.kts`
   Tambahkan di bagian bawah:
   ```kotlin
   apply(plugin = "com.google.gms.google-services")
   ```

5. **Copy Kredensial ke firebase_options.dart**
   Dari Firebase Console → Project Settings → General:
   - Salin API Key
   - Salin App ID
   - Update file `lib/firebase_options.dart`

#### Untuk Web:

1. **Tambahkan Web App di Firebase Console**
   - Klik icon Web (</>)
   - Beri nama app
   - Copy konfigurasi yang muncul

2. **Update firebase_options.dart**
   Masukkan kredensial web ke bagian `FirebaseOptions web`

---

## Struktur File yang Perlu Diperhatikan

```
android/
├── app/
│   ├── google-services.json          ← File dari Firebase Console
│   └── build.gradle.kts              ← Tambahkan plugin google-services
└── build.gradle.kts                  ← Tambahkan classpath

lib/
└── firebase_options.dart             ← File konfigurasi Firebase
```

---

## Firestore Rules untuk Development

Di Firebase Console → Firestore Database → Rules, gunakan:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;  // HANYA UNTUK DEVELOPMENT!
    }
  }
}
```

⚠️ **WARNING**: Rules ini membolehkan siapa saja membaca/menulis data. Hanya untuk development!

---

## Firestore Rules untuk Production

Untuk production, gunakan rules yang lebih aman:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /contacts/{contactId} {
      // Hanya pengguna yang terautentikasi yang bisa akses
      allow read, write: if request.auth != null;
      
      // Atau jika tidak pakai auth, bisa limit berdasarkan IP atau lainnya
      // allow read: if request.time < timestamp.date(2024, 12, 31);
    }
  }
}
```

---

## Testing Koneksi Firebase

Setelah setup, jalankan aplikasi dan cek log:

```bash
flutter run
```

Jika koneksi berhasil, Anda akan melihat log seperti:
```
[firebase_core] Successfully initialized Firebase
```

---

## Troubleshooting

### Error: "No Firebase App '[DEFAULT]' has been created"
**Solusi**: Pastikan `Firebase.initializeApp()` dipanggil di `main()` sebelum `runApp()`.

### Error: "MissingPluginException"
**Solusi**: 
```bash
flutter clean
flutter pub get
flutter run
```

### Error: "Building with plugins requires symlink support" (Windows)
**Solusi**: 
1. Tekan `Win + X` dan pilih "Windows PowerShell (Admin)"
2. Jalankan: `start ms-settings:developers`
3. Enable "Developer Mode"
4. Restart VS Code dan jalankan lagi

### Error: "Failed to connect to Firestore"
**Solusi**: 
- Pastikan internet aktif
- Cek apakah Firestore Database sudah dibuat di Firebase Console
- Verifikasi kredensial di `firebase_options.dart`

### Data tidak muncul di aplikasi
**Solusi**:
- Cek Firestore Rules (pastikan allow read/write)
- Lihat data di Firebase Console → Firestore Database
- Cek log error di aplikasi

---

## Verifikasi Setup

Checklist untuk memastikan setup benar:

- [ ] Firebase project sudah dibuat
- [ ] Firestore Database sudah dibuat
- [ ] `firebase_options.dart` sudah dikonfigurasi
- [ ] Dependencies sudah diinstall (`flutter pub get`)
- [ ] Aplikasi bisa running tanpa error
- [ ] Firestore rules sudah diatur (minimal test mode)

---

## Next Steps

Setelah setup selesai:
1. Jalankan aplikasi: `flutter run`
2. Tambahkan kontak pertama
3. Cek di Firebase Console apakah data tersimpan
4. Test fitur hapus dan restore

Selamat menggunakan aplikasi!
