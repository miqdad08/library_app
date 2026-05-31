# Perpustakaan Digital - Coding Challenge PT. Indekstat Konsultan Indonesia

Projek aplikasi mobile Perpustakaan Digital menggunakan Flutter ini dibangun sebagai bagian dari coding challenge untuk proses seleksi masuk di PT. Indekstat Konsultan Indonesia.

Aplikasi ini menggunakan Clean Architecture (Data, Domain, Presentation) dan BLoC sebagai state management-nya.

---

## Preview Aplikasi

Berikut adalah mockup desain dari aplikasi Perpustakaan Digital:

| Halaman Login | Katalog Buku | Detail & Peminjaman |
|:---:|:---:|:---:|
| ![Login Mockup](assets/images/login_screen_mockup.png) | ![Dashboard Mockup](assets/images/dashboard_screen_mockup.png) | ![Detail Mockup](assets/images/book_detail_mockup.png) |

---

## Video Demo

Berikut adalah video demo singkat penggunaan aplikasi:

[![Video Demo](https://img.youtube.com/vi/ipSQ1IYY0wQ/0.jpg)](https://youtu.be/ipSQ1IYY0wQ)

*(Catatan: Klik gambar di atas untuk menonton video demo aplikasi di YouTube)*

---

## Tech Stack & Library Utama
* Framework: Flutter (Dart SDK >= 3.8.1)
* State Management: flutter_bloc & equatable
* HTTP Client: dio
* Penyimpanan Lokal: flutter_secure_storage (simpan token JWT)
* Dependency Injection: get_it
* Env Variable: flutter_dotenv

---

## Arsitektur & Struktur Folder

Projek ini menerapkan Clean Architecture dengan struktur folder per fitur (feature-first):

```text
lib/
├── core/                         # Konfigurasi & utilitas global
│   ├── constants/                # Tema warna, gaya tulisan, & endpoint API
│   ├── error/                    # Exception & Failure handling
│   ├── network/                  # Dio Client & Interceptor (untuk JWT)
│   ├── router/                   # Navigasi (AppRouter)
│   └── usecases/                 # Base UseCase class
├── features/                     # Fitur-fitur aplikasi
│   ├── auth/                     # Fitur Login
│   ├── book/                     # Fitur Katalog & Detail Buku
│   ├── borrowing/                # Fitur Riwayat & Pembuatan Peminjaman Buku
│   ├── home/                     # Bottom Navigation Bar
│   └── splash/                   # Halaman awal (Cek auto-login)
├── injection_container.dart      # Konfigurasi Dependency Injection (GetIt)
└── main.dart                     # Entry point utama aplikasi
```

Setiap fitur dibagi menjadi 3 layer utama:
1. Domain Layer: Pure Dart (bebas dari dependensi Flutter). Berisi Entity, Repository (interface), dan UseCase.
2. Data Layer: Berisi Data Source (Dio remote), Model (mapping JSON), dan implementasi dari kontrak Repository.
3. Presentation Layer: Berisi BLoC (event & state) dan Screens/Widgets (UI).

---

## Alur API & Autentikasi Token

Aplikasi menggunakan Dio dengan interceptor kustom (ApiInterceptor) untuk mempermudah handling token:

1. Simpan Token: Setelah login sukses melalui endpoint /login, token disimpan di FlutterSecureStorage (Keychain di iOS & EncryptedSharedPreferences di Android).
2. Otomatis Otorisasi: Interceptor menempelkan header Authorization: Bearer <access_token> secara otomatis pada setiap request.
3. Auto-Refresh Token (401 Handling): Jika access token kedaluwarsa (API merespon 401), interceptor otomatis menembak POST /refresh-token:
   * Jika sukses: Token baru disimpan dan request yang sempat gagal tadi otomatis diulangi (retry).
   * Jika gagal: Token dihapus, sesi login dianggap habis, dan user otomatis dialihkan kembali ke halaman Login.

Endpoints Utama:
* POST /login
* POST /refresh-token
* GET /buku (Ambil daftar buku)
* GET /buku/$id (Detail buku berdasarkan ID)
* GET /admin/peminjaman (Daftar peminjaman user)
* POST /admin/peminjaman/create (Peminjaman buku baru)

---

## Alur Halaman

1. Splash Screen: Cek apakah token user tersimpan di memori untuk keperluan auto-login.
2. Login Screen: Form login dengan validasi serta fitur tampilkan/sembunyikan password.
3. Home Screen: Mengelola bottom navigation bar menggunakan IndexedStack agar state halaman tidak hilang saat berpindah tab.
4. Book List Screen: Katalog buku dengan fitur pencarian, filter kategori, status stok buku, serta loading shimmer.
5. Book Detail Screen: Rincian detail buku (judul, sinopsis, dsb) dan tombol pinjam buku.
6. Borrowing History Screen: Riwayat peminjaman user dengan status badge (Dipinjam, Dikembalikan, Terlambat).

---

## Cara Menjalankan Projek

### Persiapan
* Pastikan Flutter SDK sudah terpasang.
* Buat file .env di root direktori projek, isi dengan:
  ```env
  BASE_URL=http://localhost:8001/api/v1
  ```

### Jalankan Perintah
1. Tarik package:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi:
   ```bash
   flutter run
   ```
