# CineCatalog — Aplikasi Katalog Film (UAS Pemrograman Mobile)

| | |
|---|---|
| **Nama** | Hafiz Fiqul Ahmad |
| **NIM** | 240605110153 |
| **Kelas** | Pemrograman Mobile — Praktikum A |
| **Dosen Pengampu** | A’la Syauqi, M.Kom |

## Deskripsi Singkat Aplikasi

**CineCatalog** adalah aplikasi *mobile* katalog film yang dibuat dengan **Flutter** dan bahasa pemrograman **Dart**. Data film diambil secara langsung dari **The Movie Database (TMDB) API**, sehingga pengguna dapat menelusuri ribuan film populer, mencari dan menyaring film berdasarkan genre, membaca detail beserta ulasan penonton, serta mengenal tokoh-tokoh film.

Aplikasi ini merupakan pengembangan dari project **UTS** (katalog film Studio Ghibli dengan dua halaman: daftar film dan detail film). Pada **UAS**, fungsi utama UTS tetap dipertahankan, kemudian ditambahkan akun pengguna, halaman Eksplorasi, Watchlist, Profil, dan notifikasi yang saling terhubung melalui navigasi.

## Fitur Utama

1. **Katalog film populer:** menampilkan poster, judul, tahun, genre, sutradara, dan rating dari TMDB, dilengkapi tombol *Muat Film Lainnya* (paginasi).
2. **Pencarian real-time:** mencari film berdasarkan judul, sutradara, atau genre.
3. **Filter genre:** chip genre resmi TMDB berbahasa Indonesia.
4. **Detail film dan ulasan:** banner, poster, sutradara, produser, durasi, skor rating (0–100), dan ulasan asli penonton dari TMDB.
5. **Penanganan kondisi asinkron:** tampilan *Loading*, *Success*, dan *Error* lengkap dengan tombol **Coba Lagi**.
6. **Login dan Registrasi:** akun dan sesi tersimpan di perangkat, sehingga tidak perlu login ulang.
7. **Eksplorasi Karakter Film:** daftar tokoh film populer beserta karya yang dikenal.
8. **Watchlist, Favorit, dan Histori Ditonton:** koleksi film pribadi pengguna yang tetap tersimpan meskipun aplikasi ditutup.
9. **Profil:** identitas pengguna, statistik, histori, favorit, edit profil, dan logout.
10. **Notifikasi lokal:** pengingat jadwal menonton dan rekomendasi film, lengkap dengan riwayat notifikasi.

## Fitur dan Halaman Baru pada UAS

| Halaman / Fitur | Berkas | Penjelasan | Cara Mengakses (Navigasi) |
|---|---|---|---|
| **Login** | `screens/login_screen.dart` | Masuk menggunakan email/username dan kata sandi. Muncul pesan jika data salah. | Halaman pertama jika belum login |
| **Registrasi** | `screens/register_screen.dart` | Membuat akun baru dengan validasi input dan pengecekan email/username ganda. | Tombol **Daftar Sekarang** di halaman Login (`Navigator.push`) |
| **Eksplorasi** | `screens/explore_screen.dart` | Menampilkan tokoh film populer dari endpoint `/person/popular`, dengan pencarian, filter genre, dan *Muat Karakter Lainnya*. | Menu **Eksplorasi** pada navigasi bawah |
| **Watchlist & Notifikasi** | `screens/watchlist_screen.dart` | Menampilkan daftar film yang ingin ditonton dan riwayat notifikasi. Tersedia tombol untuk mengirim notifikasi rekomendasi. | Menu **Watchlist** atau ikon lonceng di Home |
| **Profil** | `screens/profile_screen.dart` | Menampilkan data pengguna, statistik, tab *Histori Ditonton* dan *Daftar Favorit*, *Edit Profil*, dan *Logout* (dengan dialog konfirmasi). | Menu **Profil** pada navigasi bawah |
| **Tombol aksi di Detail Film** | `screens/detail_screen.dart` | Menyediakan tombol *Watchlist*, *Favorit*, *Tandai Ditonton*, dan *Ingatkan Nonton* (memilih jam lalu mengirim notifikasi). | Ketuk kartu film di Home, Watchlist, atau Profil |
| **Navigasi bawah** | `main.dart` | `NavigationBar` dengan 4 menu (Katalog Film, Eksplorasi, Watchlist, Profil) dan `IndexedStack`. | Selalu tampil setelah login |

**Alur aplikasi:** Buka aplikasi → cek sesi → **Login** / **Registrasi** → **Home (Katalog Film)** → Detail Film / Eksplorasi / Watchlist / **Profil** → **Logout** → kembali ke Login.

**Perubahan dari UTS:** sumber data dipindahkan dari Studio Ghibli API ke TMDB API (jumlah film jauh lebih banyak, genre resmi, ulasan asli, dan data tokoh film). Penanganan data asinkron diubah dari `FutureBuilder` menjadi `async`/`await` dengan state *loading*, *success*, dan *error*, supaya data halaman berikutnya dapat ditambahkan (paginasi).

## Teknologi dan Package yang Digunakan

- **Framework:** Flutter (Material Design 3, tema gelap)
- **Bahasa:** Dart (SDK `^3.13.2`)
- **Sumber data:** [TMDB API](https://developer.themoviedb.org/docs) dengan base URL `https://api.themoviedb.org/3`
  - `/discover/movie`: daftar film populer
  - `/genre/movie/list?language=id-ID`: nama genre
  - `/movie/{id}?append_to_response=credits,reviews`: detail, kru, dan ulasan
  - `/person/popular`: tokoh film
- **Penyimpanan lokal:** SharedPreferences (akun, sesi, profil, watchlist, favorit, histori)

| Package | Versi | Kegunaan |
|---|---|---|
| [`http`](https://pub.dev/packages/http) | ^1.2.0 | Mengirim request HTTP GET ke TMDB API dan menerima respons JSON |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | ^2.3.0 | Menyimpan data akun, sesi login, dan koleksi film di perangkat |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | ^18.0.1 | Menampilkan notifikasi lokal (pengingat menonton dan rekomendasi) |
| `cupertino_icons` | ^1.0.8 | Ikon bawaan |

Izin Android (`AndroidManifest.xml`): `INTERNET` dan `POST_NOTIFICATIONS` (wajib untuk Android 13 ke atas).

## Struktur Folder Project

```text
lib/
├── main.dart                     # Cek sesi login, tema, NavigationBar 4 menu
├── models/
│   ├── movie_model.dart          # Model Movie + konversi JSON TMDB (fromTmdbJson, toJson/fromJson)
│   └── explore_model.dart        # Model tokoh film (Eksplorasi)
├── services/
│   ├── api_service.dart          # Request ke TMDB API, cek status respons, paginasi, detail
│   ├── auth_service.dart         # Registrasi, login, sesi, logout
│   ├── profile_service.dart      # Data profil pengguna
│   ├── watchlist_service.dart    # Penyimpanan watchlist
│   ├── favorites_service.dart    # Penyimpanan film favorit
│   ├── history_service.dart      # Histori film yang sudah ditonton
│   └── notification_service.dart # Notifikasi lokal + riwayat notifikasi
└── screens/
    ├── login_screen.dart         # [UAS] Halaman login
    ├── register_screen.dart      # [UAS] Halaman registrasi
    ├── home_screen.dart          # [UTS, dikembangkan] Katalog, pencarian, filter genre
    ├── detail_screen.dart        # [UTS, dikembangkan] Detail, ulasan, tombol aksi
    ├── explore_screen.dart       # [UAS] Eksplorasi tokoh film
    ├── watchlist_screen.dart     # [UAS] Watchlist & riwayat notifikasi
    └── profile_screen.dart       # [UAS] Profil, histori, favorit, logout
```

## Langkah Menjalankan Aplikasi

1. Pastikan **Flutter SDK** (versi stabil yang mendukung Dart `^3.13`) dan Android Studio/emulator sudah terpasang. Cek dengan:
   ```bash
   flutter doctor
   ```
2. *Clone* repositori ini, lalu masuk ke folder project:
   ```bash
   git clone https://github.com/hafizfiqul/UAS_MobileProgramming_Praktikum_A.git
   cd UAS_MobileProgramming_Praktikum_A
   ```
3. Unduh semua dependency:
   ```bash
   flutter pub get
   ```
4. Siapkan **TMDB API Key** (gratis, daftar di [themoviedb.org](https://www.themoviedb.org/settings/api)), lalu jalankan aplikasi di emulator atau HP Android:
   ```bash
   flutter run --dart-define=TMDB_API_KEY=API_KEY_ANDA
   ```
   Jika `--dart-define` tidak diisi, aplikasi memakai nilai `defaultValue` pada `lib/services/api_service.dart`.
5. Saat pertama dibuka, buat akun melalui **Daftar Sekarang**, lalu login. Izinkan notifikasi ketika diminta agar fitur pengingat berfungsi.
6. Pastikan perangkat terhubung ke internet. Jika gagal memuat data, tekan **Coba Lagi**.
