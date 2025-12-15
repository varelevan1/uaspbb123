# Aplikasi Kontak dengan Firebase Firestore

Aplikasi kontak sederhana menggunakan Flutter dan Firebase Firestore dengan fitur:
- ✅ Menampilkan daftar kontak
- ✅ Menambahkan kontak baru
- ✅ Menghapus kontak (soft delete ke recycle bin)
- ✅ Recycle bin untuk memulihkan atau menghapus kontak secara permanen

## Setup Firebase

Untuk menjalankan aplikasi ini, Anda perlu mengonfigurasi Firebase:

### 1. Buat Project Firebase
1. Kunjungi [Firebase Console](https://console.firebase.google.com/)
2. Klik "Add project" atau "Tambahkan project"
3. Ikuti langkah-langkah untuk membuat project baru

### 2. Setup Firestore Database
1. Di Firebase Console, pilih project Anda
2. Klik "Firestore Database" di menu sidebar
3. Klik "Create database"
4. Pilih "Start in test mode" (untuk development)
5. Pilih lokasi server yang terdekat

### 3. Konfigurasi Firebase CLI
```bash
# Install Firebase CLI (jika belum)
npm install -g firebase-tools

# Login ke Firebase
firebase login

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Generate konfigurasi Firebase
flutterfire configure
```

Perintah `flutterfire configure` akan:
- Menampilkan daftar project Firebase Anda
- Memilih project yang ingin digunakan
- Generate file `firebase_options.dart` secara otomatis dengan konfigurasi yang benar

### 4. Update Firebase Options (Alternatif Manual)
Jika Anda tidak menggunakan FlutterFire CLI, update file `lib/firebase_options.dart` dengan kredensial dari Firebase Console:

1. Buka Firebase Console → Project Settings → Your apps
2. Tambahkan aplikasi untuk platform yang Anda butuhkan (Android/iOS/Web)
3. Copy kredensial ke `firebase_options.dart`

## Struktur Aplikasi

```
lib/
├── main.dart                          # Entry point aplikasi
├── firebase_options.dart              # Konfigurasi Firebase
├── models/
│   └── contact.dart                   # Model data kontak
├── services/
│   └── firestore_service.dart         # Service untuk operasi Firestore
└── pages/
    ├── home_page.dart                 # Halaman daftar kontak
    ├── add_contact_page.dart          # Halaman tambah kontak
    └── recycle_bin_page.dart          # Halaman recycle bin
```

## Fitur Aplikasi

### 1. Halaman Home (Daftar Kontak)
- Menampilkan semua kontak aktif
- Setiap kontak menampilkan nama, nomor telepon, dan email
- Tombol hapus untuk memindahkan kontak ke recycle bin
- Floating Action Button (+) untuk menambah kontak baru
- Tombol recycle bin di AppBar untuk melihat kontak yang dihapus

### 2. Halaman Tambah Kontak
- Form untuk memasukkan nama (wajib)
- Form untuk memasukkan nomor telepon (wajib)
- Form untuk memasukkan email (opsional, dengan validasi format)
- Tombol simpan untuk menyimpan kontak ke Firestore

### 3. Halaman Recycle Bin
- Menampilkan kontak yang telah dihapus
- Tombol restore untuk mengembalikan kontak
- Tombol delete permanen untuk menghapus kontak selamanya
- Tombol "Kosongkan Recycle Bin" untuk menghapus semua kontak di recycle bin

## Cara Menjalankan

```bash
# Install dependencies
flutter pub get

# Setup Firebase (PENTING!)
flutterfire configure

# Jalankan aplikasi
flutter run
```

## Catatan Penting

1. **Firebase Configuration**: Pastikan Anda sudah menjalankan `flutterfire configure` atau mengupdate `firebase_options.dart` dengan kredensial yang benar
2. **Firestore Rules**: Untuk production, ubah Firestore rules dari test mode ke rules yang lebih aman
3. **Developer Mode**: Jika error terkait symlink di Windows, enable Developer Mode di Settings
4. **Internet Connection**: Aplikasi membutuhkan koneksi internet untuk sync dengan Firestore

## Firestore Security Rules (Recommended for Production)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /contacts/{contact} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Dependencies

- `flutter` - Framework
- `firebase_core` - Firebase core functionality
- `cloud_firestore` - Cloud Firestore database
- `firebase_auth` - Firebase authentication (untuk future development)
