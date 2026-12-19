# ActionVerse Mobile (Flutter)

Aplikasi mobile **ActionVerse** — platform katalog digital & *e-commerce* action figure hasil 3D printing berbasis **Flutter**, dirancang untuk memenuhi **100% fitur wajib & MVP (P0 & P1)** pada Capstone Project Metro Institute Season 2.

---

## 1. Status & Fitur Utama

### A. Modul Pelanggan (`CUSTOMER` & *Guest Mode*)
- **Splash & Guest Mode:** Aplikasi langsung membuka halaman **Home** tanpa memaksa login di awal. Pengunjung dapat menjelajahi beranda, kategori, pencarian, filter, sort, dan detail produk secara publik.
- **Auth Trigger (Login & Register):** Login/Register otomatis diminta saat pengguna menekan `Add to Cart`, ikon `Wishlist`, atau melakukan aksi akun/transaksi (`Simpan Alamat`, `Ganti Sandi`, dll.). Mendukung autentikasi Email/Password serta tombol **Google Sign-In** (siap disambungkan ke `POST /api/v1/auth/google`).
- **Home & Katalog Produk:** Banner promo, 4 kategori utama (`Mecha`, `Anime`, `Heroes`, `Kaiju`), halaman *All Categories*, daftar *Featured Products*, *Search* (debounce 400ms), *Filter* (kategori & *In Stock*), *Sort* (terbaru, termurah, termahal), dan *Pagination* (*infinite scroll*).
- **Detail Produk:** Galeri gambar, deskripsi, stok per varian, pemilihan varian (`Standard` / `Deluxe`), tombol *Wishlist*, dan `Add to Cart`.
- **Wishlist & Shopping Cart:** Tab filter *Wishlist* (`All Items` / `In Stock`), pengubahan kuantitas cart (`-` / `+`) dengan validasi batas stok, hapus item, dan *Order Summary* otomatis (`Subtotal + Ongkir Rp 25.000 = Total`).
- **Simulasi Checkout & Konfirmasi:** Pemilihan alamat pengiriman, pemilihan metode pembayaran simulasi (`QRIS`, `BANK_TRANSFER`, `E_WALLET`), pembuatan order (`Place Order`), dan halaman *Payment Successful!* beserta nomor order.
- **Profil & Akun:** Edit profil, CRUD *Alamat Pengiriman* (dengan penanda `isDefault`), *Order History* (rincian item & pembatalan pesanan status `PENDING`), *Keamanan* (ganti kata sandi), dan *Help & Support* (FAQ).

### B. Modul Admin Mobile (`ADMIN`)
Akun dengan `role: "ADMIN"` otomatis diarahkan ke **Admin Shell** (`lib/screens/admin/admin_shell.dart`):
- **Dashboard:** Ringkasan `Total Revenue`, `Orders Completed`, `Total Customers`, `Total Products`, grafik *Revenue Trend*, dan *Top Products*.
- **Stocks:** Filter stok (`All Stock`, `Highest`, `Lowest`, `Out of Stock`), pencarian nama/SKU, serta form Tambah, Edit, dan Hapus produk.
- **Orders:** Daftar pesanan masuk, pencarian kode order, detail alamat/pembayaran, dan update status (`PENDING` → `PROCESSING` → `SHIPPED` → `DELIVERED` / `CANCELLED`).
- **Customers:** Daftar pelanggan terdaftar beserta jumlah order.
- **Settings:** Ubah nama admin, ganti kata sandi, dan Logout.

---

## 2. Tech Stack & Struktur Folder

- **Framework:** Flutter (Material 3) & Dart (`^3.13.3`)
- **State Management:** `provider`
- **Networking:** `http` (terpusat di `ApiClient` dengan timeout 20 detik)
- **Local Session:** `shared_preferences` (penyimpanan token JWT)
- **Formatting:** `intl` (format mata uang Rupiah `Rp` & tanggal)

```text
lib/
├── main.dart                         # Entry point & MultiProvider setup
├── core/
│   ├── constants/api_constants.dart  # Base URL & seluruh endpoint REST API
│   ├── network/
│   │   ├── api_client.dart           # HTTP wrapper, JWT header, Idempotency-Key, 401 handler
│   │   └── api_exception.dart        # Model error & PaginationMeta
│   ├── theme/app_theme.dart          # Palet warna, gradasi, shadow, tema Figma ActionVerse
│   └── utils/
│       ├── action_guard.dart         # Anti spam-click / double-submit & generator Idempotency-Key
│       ├── formatters.dart           # Formatter Rupiah (IDR) & tanggal
│       └── validators.dart           # Validasi email, password (min 8), telepon, kode pos
├── models/                           # Data model & JSON parser (User, Product, Cart, Order, Admin, dll.)
├── services/                         # Pemanggil endpoint API per domain
├── providers/                        # State management & business logic client
├── widgets/                          # Komponen UI reusable (BottomNav, ProductCard, AppPageHeader, dll.)
└── screens/                          # Seluruh halaman UI (Splash, Auth, Home, Catalog, Cart, Checkout, Profile, Admin)
```

---

## 3. Cara Menjalankan & Build Aplikasi

### Prasyarat
- Flutter SDK terpasang (`flutter doctor` bersih)
- Untuk testing Web: Google Chrome
- Untuk testing Mobile / Demo Day: Android Emulator atau HP Android (USB Debugging + `scrcpy`)

### Jalankan di Chrome (Preview UI / Development)
```powershell
flutter pub get
flutter run -d chrome
```
> **Tips:** Tekan `F12` lalu `Ctrl + Shift + M` di Chrome untuk mengaktifkan mode tampilan HP (pilih ukuran `412 × 892` agar sesuai proporsi Figma).

### Jalankan dengan Custom URL Back-End
```powershell
flutter run --dart-define=API_BASE_URL=https://domain-be-kamu.up.railway.app/api/v1
```

### Build APK Release (Untuk Demo Day)
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://domain-be-kamu.up.railway.app/api/v1
```
Output APK berada di: `build/app/outputs/flutter-apk/app-release.apk`.

### Analisis & Unit Test
```powershell
flutter analyze
flutter test
```

---

## 4. Panduan Integrasi untuk Tim Back-End

### A. Konfigurasi Base URL
Ubah `defaultValue` di `lib/core/constants/api_constants.dart` ke URL server *live* (Railway/Render), atau gunakan flag `--dart-define=API_BASE_URL=...` saat build:
```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api.actionverse.id/api/v1',
);
```

### B. Standar Format Respons & Header
- **Header Request dari Mobile:**
  - `Content-Type: application/json`
  - `Accept: application/json`
  - `Authorization: Bearer <jwt_token>` (otomatis dikirim pada endpoint terproteksi)
  - `Idempotency-Key: av-<timestamp>-<random>` (dikirim pada aksi mutasi kritis seperti `POST /orders/checkout`, `POST /cart`, `POST /auth/register`, `POST /addresses`, `PATCH /orders/:id/cancel`, dan `POST /admin/products`)
- **Format JSON Respons Sukses:**
  ```json
  {
    "success": true,
    "message": "Berhasil mengambil data",
    "data": {},
    "meta": {
      "page": 1,
      "limit": 12,
      "totalItems": 48,
      "totalPages": 4
    }
  }
  ```
- **Format JSON Respons Error:**
  ```json
  {
    "success": false,
    "message": "Pesan error yang ditampilkan ke pengguna"
  }
  ```
- **CORS:** Jika Mobile juga dites lewat `flutter run -d chrome`, pastikan server Express mengaktifkan `cors` untuk origin localhost browser.

### C. Daftar Endpoint yang Dipanggil Mobile (`/api/v1`)

| Grup | Method & Endpoint | Keterangan |
| :--- | :--- | :--- |
| **Auth** | `POST /auth/register` | Body: `{ name, email, password }` → return `{ token, user }` |
| | `POST /auth/login` | Body: `{ email, password }` → return `{ token, user }` (`role`: `CUSTOMER` \| `ADMIN`) |
| | `POST /auth/google` | Body: `{ idToken }` → return `{ token, user }` |
| | `POST /auth/logout` | Logout sesi |
| | `GET /auth/me` | Profil user yang sedang login |
| **Katalog Publik** | `GET /categories` | Daftar kategori (`id, name, slug, imageUrl`) |
| | `GET /products` | Query: `?search=&category=&inStock=&featured=&sort=&page=&limit=` (`sort`: `newest`, `price_asc`, `price_desc`) |
| | `GET /products/:id` | Detail produk + `images[]` + `variants[]` |
| **Wishlist** | `GET /wishlists` | Query opsional: `?inStock=true` |
| | `POST /wishlists` | Body: `{ productId }` (toggle) |
| | `DELETE /wishlists/:productId` | Hapus produk dari wishlist |
| **Cart** | `GET /cart` | Return `{ items[], subtotal, shippingCost, total }` (flat shipping `25000`) |
| | `POST /cart` | Body: `{ productId, variantId, quantity }` |
| | `PATCH /cart/:itemId` | Body: `{ quantity }` |
| | `DELETE /cart/:itemId` | Hapus item keranjang |
| **Profil & Alamat** | `PUT /profile` | Body: `{ name, phone }` |
| | `PUT /profile/password` | Body: `{ oldPassword, newPassword }` |
| | `GET /addresses` | Daftar alamat milik user |
| | `POST /addresses` | Body: `{ label, recipientName, phone, fullAddress, city, postalCode, isDefault }` |
| | `PUT /addresses/:id` | Edit alamat / ubah `isDefault` |
| | `DELETE /addresses/:id` | Hapus alamat |
| **Checkout & Order** | `POST /orders/checkout` | Body: `{ addressId, paymentMethod }` → transaksi atomik potong stok & kosongkan cart |
| | `GET /orders` | Riwayat pesanan pelanggan |
| | `GET /orders/:id` | Detail 1 pesanan + `items[]` |
| | `PATCH /orders/:id/cancel` | Batalkan order `PENDING` (auto-restock) |
| **Admin (`ADMIN`)** | `GET /admin/dashboard` | `{ ordersCompleted, totalRevenue, totalCustomers, totalProducts, revenueTrend[], topProducts[] }` |
| | `GET /admin/products` | Query: `?stockFilter=all\|highest\|lowest\|out_of_stock&search=` |
| | `POST /admin/products` | Tambah produk + varian |
| | `PUT /admin/products/:id` | Update produk + varian |
| | `DELETE /admin/products/:id` | Hapus / nonaktifkan produk |
| | `GET /admin/orders` | Query: `?search=&status=` |
| | `PATCH /admin/orders/:id/status` | Body: `{ status }` (`PENDING`, `PROCESSING`, `SHIPPED`, `DELIVERED`, `CANCELLED`) |
| | `GET /admin/customers` | Query: `?search=` |

### D. Akun Uji Seeder (Demo Day)
- **Admin:** `admin@actionverse.id` / `Admin123!` (`role: ADMIN`)
- **Customer:** `raka@actionverse.id` / `User123!` (`role: CUSTOMER`)

---

## 5. Validasi & Keamanan Sisi Mobile

1. **Anti Spam-Click / Double-Submit:** `ActionGuard` (`lib/core/utils/action_guard.dart`) mengunci aksi *in-flight* di semua provider dan menonaktifkan tombol selama proses berjalan, didukung header `Idempotency-Key` pada endpoint mutasi kritis.
2. **Validasi Input Form:** Validasi format email, panjang kata sandi min. 8 karakter + konfirmasi kecocokan, nomor telepon (9–15 digit), dan kode pos (5 digit).
3. **Validasi Stok & Transaksi:** Pembatasan kuantitas cart (`1 <= qty <= availableStock`), penonaktifan tombol *Checkout* jika stok kurang, dan pembatalan order hanya diizinkan saat status `PENDING`.
4. **Proteksi Sesi & Error State:** Pembersihan token otomatis saat menerima `401 Unauthorized`, timeout jaringan 20 detik, serta penanganan *Loading*, *Empty State*, dan *Error State + Retry* di setiap layar data API.
