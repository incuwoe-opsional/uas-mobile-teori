# PokéDex — Aplikasi Mobile Pemrograman Mobile (UAS)

**Identitas Mahasiswa**
- **Nama**: Muhammad Irzya Tirtana
- **NIM**: 240605110056
- **Mata Kuliah**: Pemrograman Mobile (Teori)
- **Jurusan**: Teknik Informatika, Fakultas Sains dan Teknologi, UIN Maulana Malik Ibrahim Malang

---

## Deskripsi Singkat Aplikasi
**PokéDex** adalah aplikasi mobile berbasis **Flutter** dan **Dart** yang menyajikan katalog serta informasi lengkap Pokémon menggunakan REST API publik **PokéAPI v2** (`https://pokeapi.co/api/v2/`). Aplikasi ini merupakan pengembangan berkelanjutan dari proyek **Ujian Tengah Semester (UTS)** ([pokemok](https://github.com/incuwoe-opsional/pokemok)) dengan penambahan fitur autentikasi lokal, eksplorasi berdasarkan tipe Pokémon, manajemen Pokémon favorit, dan halaman profil pengguna yang terintegrasi penuh melalui navigasi antarhalaman.

---

## Fitur Utama Aplikasi (Hasil UTS)
1. **Daftar 151 Pokémon (`Home`)**: Menampilkan katalog 151 Pokémon generasi pertama beserta nomor ID dan official artwork dari PokéAPI (`/api/v2/pokemon/?limit=151&offset=0`).
2. **Pencarian Pokémon**: Menyaring daftar Pokémon secara *real-time* berdasarkan kata kunci nama pada kolom pencarian.
3. **Halaman Detail Pokémon (`PokemonDetailPage`)**: Mengambil data detail Pokémon (`/api/v2/pokemon/{id}/`) mencakup gambar artwork, tipe Pokémon, tinggi & berat badan, *abilities*, dan statistik dasar (*base stats*).
4. **Penanganan Asynchronous (`FutureBuilder`)**: Menangani status *Loading* (`CircularProgressIndicator`), *Success*, dan *Error* beserta tombol **Coba Lagi** untuk memuat ulang data.

---

## Fitur & Halaman Baru yang Ditambahkan pada UAS
1. **Autentikasi Pengguna (`LoginPage`, `RegisterPage`, `AuthGate`, & `AuthService`)**
   - Registrasi akun baru dan proses login dengan penyimpanan data akun dan status sesi lokal menggunakan `shared_preferences`.
   - `AuthGate` pada `main.dart` secara otomatis memeriksa status sesi (`AuthService.isLoggedIn()`) saat aplikasi dibuka untuk mengarahkan pengguna ke `Home` atau `LoginPage`.
2. **Eksplorasi Berdasarkan Tipe Pokémon (`PokemonTypePage`)**
   - Halaman baru yang dapat diakses dari ikon kategori pada AppBar `Home`.
   - Mengambil data Pokémon berdasarkan tipe yang dipilih melalui endpoint PokéAPI `/api/v2/type/{type}/` (`FetchPokemon.fetchPokemonByType()`), melakukan deduplikasi ID, menampilkan status *Loading/Success/Error*, dan terhubung langsung ke `PokemonDetailPage`.
3. **Manajemen Pokémon Favorit (`PokemonFavoritesPage` & `FavoriteService`)**
   - Pengguna dapat menandai atau menghapus Pokémon favorit melalui tombol favorit di `PokemonDetailPage` (`FavoriteService.toggleFavorite()`).
   - Halaman `PokemonFavoritesPage` menampilkan seluruh Pokémon favorit yang tersimpan secara persisten di penyimpanan lokal (`shared_preferences`), dapat dibuka detailnya, atau dihapus langsung dari daftar.
4. **Halaman Profil Pengguna (`ProfilePage`)**
   - Menampilkan informasi pengguna yang sedang login (nama pengguna dan email) serta ringkasan jumlah Pokémon favorit yang tersimpan.
   - Dilengkapi tombol **Logout** dengan dialog konfirmasi (`AlertDialog`) yang menghapus status sesi dan mengarahkan kembali ke `LoginPage` (`Navigator.pushAndRemoveUntil`).

---

## Struktur Folder Utama (`lib/`)
```text
lib/
├── main.dart                     # Entry point (PokedexApp & AuthGate)
├── model/
│   └── pokemon.dart              # Model class Pokemon (fromJson, displayName, imageUrl)
├── view/
│   ├── home.dart                 # Halaman utama (daftar 151 Pokémon, pencarian, navigasi)
│   ├── pokemon_detail.dart       # Detail Pokémon + toggle favorit
│   ├── pokemon_type.dart         # [UAS] Halaman filter Pokémon berdasarkan tipe
│   ├── pokemon_favorites.dart    # [UAS] Halaman daftar Pokémon favorit
│   ├── login_page.dart           # [UAS] Halaman login
│   ├── register_page.dart        # [UAS] Halaman pendaftaran akun
│   └── profile_page.dart         # [UAS] Halaman profil & logout
└── viewmodel/
    ├── fetchpokemon.dart         # Pengambilan REST API PokéAPI (list, detail, by type)
    ├── auth_service.dart         # [UAS] Layanan autentikasi & sesi lokal
    └── favorite_service.dart     # [UAS] Layanan penyimpanan favorit lokal
```

---

## Teknologi dan Package yang Digunakan
- **Framework & Bahasa**: Flutter (Material 3) & Dart (`sdk: ^3.13.3`)
- **REST API**: [PokéAPI v2](https://pokeapi.co/) (`https://pokeapi.co/api/v2/`)
- **Package Utama (`pubspec.yaml`)**:
  - `http: ^1.1.0` — Melakukan HTTP GET request ke endpoint PokéAPI dengan timeout 20 detik.
  - `shared_preferences: ^2.5.6` — Menyimpan data akun, status login, dan daftar Pokémon favorit secara persisten di perangkat.
  - `json_annotation: ^4.9.0` & `json_serializable: ^6.7.1` — Pendukung serialisasi/deserialisasi data JSON.
  - `readmore: ^2.2.0` — Menampilkan teks deskripsi yang ringkas dan dapat diperluas.
  - `cupertino_icons: ^1.0.8` — Koleksi ikon pendukung UI.

---

## Langkah Menjalankan Aplikasi
1. Pastikan **Flutter SDK** dan **Android Studio / Emulator** (atau perangkat Android dengan *USB debugging*) sudah terpasang dengan benar (`flutter doctor`).
2. Clone repositori ini:
   ```bash
   git clone https://github.com/incuwoe-opsional/uas-mobile-teori.git
   cd uas-mobile-teori
   ```
3. Unduh seluruh dependency Flutter:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi pada emulator atau perangkat nyata:
   ```bash
   flutter run
   ```
5. Pada saat pertama kali dibuka, buat akun baru melalui menu **Daftar** (`RegisterPage`), lalu masuk menggunakan akun tersebut untuk mengakses seluruh fitur **PokéDex**.
