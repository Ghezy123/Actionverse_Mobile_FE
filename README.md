# ActionVerse Mobile

**ActionVerse** adalah aplikasi mobile katalog digital dan *e-commerce* *action figure* hasil **3D printing** yang dibangun dengan **Flutter**. Aplikasi ini dirancang untuk kolektor dan penggemar figur (*Mecha, Anime, Heroes, Kaiju*) agar dapat menjelajahi katalog, menyimpan favorit, melakukan simulasi transaksi, memantau status pesanan, serta memungkinkan pengelola toko (**Admin**) mengatur produk, stok, pesanan, dan pelanggan langsung dari perangkat mobile.

---

## Fitur Utama

### 1. Akses Tamu (*Guest Mode*) & Autentikasi
- **Splash Screen:** Memulihkan sesi login secara otomatis di latar belakang, lalu langsung mengarahkan pengguna ke halaman **Home** (*Guest Mode*) atau **Admin Panel** (khusus akun ber-role `ADMIN`).
- **Jelajah Tanpa Login:** Pengunjung dapat membuka tab `Home`, `Wishlist`, `Cart`, dan `Profile` serta menjelajahi seluruh katalog, kategori, pencarian, filter, pengurutan, dan detail produk tanpa harus login terlebih dahulu.
- **Auth Trigger:** Login/Register otomatis diminta saat pengguna menekan `Add to Cart`, ikon `Wishlist`, atau melakukan aksi transaksi dan pengelolaan akun.
- **Metode Login & Registrasi:**
  - Email & Password (dengan validasi format email, kata sandi minimal 8 karakter, dan konfirmasi kecocokan kata sandi).
  - **Google Sign-In** (menggunakan `google_sign_in`).

### 2. Katalog & Detail Produk
- **Beranda (Home):** Sticky header dengan logo, ikon notifikasi (beserta badge jumlah belum dibaca), ikon pencarian, banner promo, 4 kategori utama (`Mecha`, `Anime`, `Heroes`, `Kaiju`), serta daftar *Featured Products*.
- **Semua Kategori (*All Categories*):** Grid seluruh kategori produk yang tersedia.
- **Pencarian, Filter & Pengurutan (*Search Result*):**
  - Pencarian produk dengan *debounce* 400ms agar tidak membebani jaringan.
  - Filter berdasarkan kategori dan ketersediaan stok (*In Stock*).
  - Pengurutan berdasarkan **Terbaru**, **Harga Terendah**, dan **Harga Tertinggi**.
  - *Infinite scroll pagination* saat menggulir ke bawah.
- **Detail Produk:** Galeri gambar, nama & deskripsi figur, harga sesuai varian terpilih, indikator sisa stok, rating produk, pilihan varian edisi (`Standard` / `Deluxe`), tombol favorit (*Wishlist*), dan `Add to Cart`.

### 3. Wishlist, Keranjang & Simulasi Checkout
- **Wishlist:** Filter `All Items` dan `In Stock`, serta tombol hapus item dari daftar favorit.
- **Keranjang Belanja (*Shopping Cart*):**
  - Pengubahan kuantitas (`-` / `+`) yang dibatasi otomatis sesuai stok tersedia.
  - Hapus item dari keranjang.
  - Ringkasan biaya otomatis (`Subtotal + Ongkos Kirim flat Rp 25.000 = Total`).
  - Tombol `Checkout` otomatis dinonaktifkan jika keranjang kosong atau terdapat item yang melebihi stok.
- **Checkout & Konfirmasi Pembayaran:**
  - Memilih atau mengelola alamat pengiriman.
  - Pilihan metode pembayaran simulasi (`QRIS`, `Transfer Bank`, `E-Wallet`).
  - Halaman **Payment Successful!** beserta nomor pesanan unik, ringkasan total, tombol lihat detail pesanan, dan tombol lanjut belanja.

### 4. Profil, Pesanan, Keamanan & Notifikasi
- **Profil:** Menampilkan nama & email pengguna, serta form **Edit Profil** (nama & nomor telepon).
- **Alamat Pengiriman:** Tambah, edit, hapus, dan atur alamat utama (*default*) dengan validasi nomor telepon dan kode pos 5 digit.
- **Riwayat Pesanan (*Order History*):**
  - Daftar transaksi lengkap dengan badge status (`PENDING`, `PROCESSING`, `SHIPPED`, `DELIVERED`, `CANCELLED`).
  - Modal detail pesanan (daftar item, alamat pengiriman, metode pembayaran, total).
  - Pembatalan pesanan oleh pelanggan selama status masih `PENDING`.
- **Keamanan Akun:**
  - Untuk akun **Email & Password**: form ganti kata sandi (verifikasi kata sandi lama & baru).
  - Untuk akun **Google Sign-In**: menampilkan informasi bahwa kata sandi dan keamanan dikelola langsung oleh akun Google pengguna.
- **Notifikasi (*In-App* & *Push Notification*):**
  - Terintegrasi dengan **Firebase Cloud Messaging (FCM)** untuk menerima notifikasi di *foreground* maupun *background*.
  - Notifikasi otomatis tercatat di aplikasi saat pertama kali dibuka (*welcome notification*) dan setelah checkout berhasil.
  - Filter `All` / `Unread` serta tombol `Mark all read`.
- **Help & Support:** Daftar pertanyaan umum (FAQ) interaktif dan informasi kontak dukungan.

### 5. Panel Admin Mobile (`ADMIN`)
Akun ber-role `ADMIN` secara otomatis diarahkan ke **Admin Shell** dengan 5 menu navigasi:
- **Dashboard:** Kartu metrik (`Total Revenue`, `Orders Completed`, `Total Customers`, `Total Products`), grafik batang sederhana *Revenue Trend*, dan daftar *Top Products*.
- **Stocks:** Pencarian nama/SKU, filter stok (`All Stock`, `Highest`, `Lowest`, `Out of Stock`), serta form tambah, edit, dan hapus produk.
- **Orders:** Daftar pesanan masuk, pencarian kode order, detail alamat/pembayaran, serta pembaruan status pesanan.
- **Customers:** Daftar pelanggan terdaftar beserta jumlah pesanannya dan kolom pencarian.
- **Settings:** Ubah nama admin, ganti kata sandi, dan *Logout*.

---

## Standar UI, Validasi & Keamanan

- **Konsistensi Desain:**
  - Palet warna gradasi putih–pink lembut (`#FFFFFF → #F9DCE4`) dengan aksen tombol gradasi (`#E08291 → #CA82A4 → #A881BC`).
  - Seluruh layar menggunakan *sticky header* putih terpisah dari konten (`AppTheme.stickyHeaderDecoration` & `AppPageHeader`), *search bar* berbingkai tipis (`AppSearchBar`), serta *input decoration theme* global.
  - Pesan error validasi ditampilkan rapi **di luar & di bawah kotak input** (`FigmaTextField`), bukan di dalam kotak.
  - Notifikasi *SnackBar* dibedakan berdasarkan konteks melalui `AppSnackBar`: **Hijau** (berhasil), **Merah** (gagal/error), dan **Abu gelap** (info).
  - Proteksi anti-overflow (`FittedBox`) pada tombol dan banner agar aman di berbagai ukuran layar.
- **Kondisi Non-Ideal:** Seluruh layar data memiliki tampilan **Loading**, **Empty State**, dan **Error State + Coba Lagi**.
- **Anti Spam-Click & Validasi:**
  - `ActionGuard` mengunci aksi yang sedang berjalan (*in-flight*) dan menonaktifkan tombol selama proses berlangsung agar tidak terjadi pengiriman/transaksi ganda.
  - Validasi input menyeluruh pada `Validators` (email, password, telepon, kode pos, dan field wajib).
  - *Auto-cleanup* sesi otomatis apabila token autentikasi sudah kedaluwarsa (`401`).

---

## Tech Stack

| Komponen | Teknologi |
| :--- | :--- |
| **Framework & Bahasa** | Flutter (Material 3) & Dart (`^3.13.3`) |
| **State Management** | `provider` |
| **Networking** | `http` |
| **Penyimpanan Sesi Lokal** | `shared_preferences` |
| **Autentikasi & Notifikasi** | `google_sign_in`, `firebase_core`, `firebase_messaging` |
| **Format Mata Uang & Tanggal** | `intl` (Rupiah / `IDR`) |
| **CI/CD Build** | GitHub Actions (`android-release.yml`) |

---

## Struktur Proyek

```text
lib/
├── main.dart                     # Inisialisasi aplikasi, Firebase & MultiProvider
├── core/
│   ├── constants/                # Konstanta konfigurasi & daftar endpoint
│   ├── network/                  # HTTP client terpusat & model exception/pagination
│   ├── theme/                    # Palet warna, gradasi, shadow, header & input theme
│   └── utils/                    # ActionGuard, AppSnackBar, Formatters, Validators, GoogleAuthHelper
├── models/                       # Data model (User, Category, Product, Cart, Wishlist, Address, Order, Admin)
├── services/                     # Service komunikasi data & Firebase Messaging
├── providers/                    # State management (Auth, Catalog, Wishlist, Cart, Order, Notification, Admin)
├── widgets/                      # Komponen UI reusable (BottomNav, Header, SearchBar, ProductCard, TextField, Button, StateViews)
└── screens/
    ├── splash/                   # Splash screen & pemulihan sesi
    ├── auth/                     # Login & Register
    ├── home/                     # Beranda pelanggan
    ├── catalog/                  # All Categories, Search Result (Filter/Sort), Product Detail
    ├── wishlist/                 # Daftar favorit
    ├── cart/                     # Keranjang belanja
    ├── checkout/                 # Checkout & Payment Confirmation
    ├── profile/                  # Profil, Alamat, Order History, Notifikasi, Keamanan, FAQ
    └── admin/                    # Dashboard, Stocks, Orders, Customers, Settings
```

---

## Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK terpasang (`flutter doctor` tanpa kendala)
- Google Chrome (untuk uji coba cepat tampilan Web) atau perangkat Android / Emulator

### Instalasi Dependency
```powershell
flutter pub get
```

### Menjalankan di Chrome (Preview UI)
```powershell
flutter run -d chrome
```
> Tekan `F12` lalu `Ctrl + Shift + M` di Chrome untuk mengaktifkan tampilan layar HP (`412 × 892`).

### Menjalankan di HP Android (dengan `scrcpy`)
1. Aktifkan **Opsi Pengembang** & **USB Debugging** di HP.
2. Hubungkan HP ke laptop dengan kabel USB data (mode **Transfer File / MTP**).
3. Pastikan perangkat terdeteksi (`adb devices`), lalu jalankan:
   ```powershell
   flutter run
   ```
4. Untuk mirroring layar HP ke laptop, jalankan `scrcpy` di terminal terpisah.

### Analisis Kode & Pengujian
```powershell
flutter analyze
flutter test
```

### Rilis APK Otomatis
Repository ini sudah dilengkapi workflow **GitHub Actions** (`.github/workflows/android-release.yml`). Setiap perubahan yang di-push ke branch `main` akan secara otomatis mem-build APK *release* bertanda tangan (*signed*) dan menerbitkannya ke halaman **Releases** di GitHub.

> **Catatan:** File sensitif seperti `.env`, `google-services.json`, `GoogleService-Info.plist`, keystore (`*.jks`, `*.keystore`, `key.properties`), folder `build/`, dan dokumen lokal sudah dikecualikan melalui `.gitignore`.
