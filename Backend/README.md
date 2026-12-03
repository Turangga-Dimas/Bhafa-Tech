# 🛒 Backend API E-Commerce Bhafa Tech (Projek Akhir)

RESTful API backend untuk aplikasi mobile e-commerce toko tunggal **Bhafa Tech** (Sparepart PC, Laptop & Perlengkapan Komputer) menggunakan **Node.js**, **Express.js**, **Sequelize ORM**, dan **MySQL (Aiven Cloud)**.

---

## 📋 Fitur Utama
- **Autentikasi & Akun**: Register & Login dengan enkripsi password (Bcrypt) dan JWT Token. Mendukung role `customer` (pembeli) dan `umkm` (penjual).
- **Toko Penjual**: Status buka/tutup toko, kelola produk, dan pesanan masuk dengan status proses per item.
- **Katalog Kategori UMKM**: Kuliner, Kerajinan Tangan, Fashion/Batik, Herbal/Pertanian lokal.
- **Katalog Produk UMKM**: CRUD produk lengkap dengan upload foto produk via Multer, filter pencarian & kategori, serta data stok & berat.
- **Keranjang Belanja (Cart)**: Tambah produk, ubah kuantitas, hapus item, dan hitung subtotal otomatis.
- **Checkout & Pesanan (Orders)**: Validasi stok otomatis, pembuatan nomor invoice unik, estimasi ongkir, dan pencatatan riwayat transaksi.
- **Pelacakan Status**: Status pesanan (`pending`, `paid`, `processing`, `shipped`, `completed`, `cancelled`).

---

## ⚙️ Persiapan & Konfigurasi

### 1. Database PostgreSQL
Database yang digunakan: **`umkm_project_akhir`**.
Tabel-tabel yang sudah otomatis tersinkronisasi:
- `users`
- `categories` (beserta seed kategori UMKM)
- `products`
- `carts`
- `orders`
- `order_items`

### 2. File `.env`
Periksa file `.env` di folder backend:
```env
PORT=5000
DB_DIALECT=postgres
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=umkm_project_akhir
DB_USER=postgres
DB_PASSWORD=Algivary10
JWT_SECRET=rahasia_super_aman_projek_akhir_umkm_2026
```

### 3. Jalankan Server
```bash
# Mode Development
npm run dev

# Atau mode Production
npm start
```

---

## 📱 Catatan Khusus Aplikasi Mobile (Android APK)
Saat menghubungkan aplikasi mobile ke backend ini:
- **Di Emulator Android Studio**: Gunakan URL `http://10.0.2.2:5000/api/v1` *(karena `localhost` di emulator merujuk ke HP virtual itu sendiri, bukan laptop Anda)*.
- **Di HP Fisik (USB Debugging / Wi-Fi)**: Gunakan IP lokal laptop Anda, misalnya: `http://192.168.1.15:5000/api/v1`.

---

## 📚 Daftar Endpoint API

### 1. Auth & Pengguna (`/api/v1/auth`)
| Method | Endpoint | Keterangan | Akses |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/register` | Mendaftar akun pembeli / UMKM | Publik |
| `POST` | `/api/v1/auth/login` | Login & dapatkan Bearer Token | Publik |
| `GET` | `/api/v1/auth/profile` | Lihat profil akun yang sedang login | Bearer Token |
| `PUT` | `/api/v1/auth/profile` | Update profil (alamat, telepon, toko) | Bearer Token |
| `PUT` | `/api/v1/auth/store-status` | Buka/tutup toko dengan `{ "is_store_open": true/false }` | UMKM |

Untuk mendaftar sebagai penjual, kirim `role: "umkm"` dan `store_name` pada endpoint register. `store_description` bersifat opsional. Pendaftaran publik tidak menerima role `admin`.

### 2. Kategori (`/api/v1/categories`)
| Method | Endpoint | Keterangan | Akses |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/categories` | Ambil semua kategori UMKM | Publik |
| `GET` | `/api/v1/categories/:id` | Ambil detail kategori & produknya | Publik |
| `POST` | `/api/v1/categories` | Tambah kategori `{ name }` | Admin Token |

### 3. Produk UMKM (`/api/v1/products`)
| Method | Endpoint | Keterangan | Akses |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/products` | Ambil semua produk (Query: `?search=...&category_id=...`) | Publik |
| `GET` | `/api/v1/products/detail/:id` | Detail 1 produk + info UMKM | Publik |
| `GET` | `/api/v1/products/my-products` | Ambil daftar produk milik toko saya | UMKM Token |
| `POST` | `/api/v1/products` | Tambah produk baru (Multipart Form / Image) | UMKM Token |
| `PUT` | `/api/v1/products/:id` | Edit produk | UMKM Token |
| `DELETE`| `/api/v1/products/:id` | Hapus produk | UMKM Token |

### 4. Keranjang Belanja (`/api/v1/cart`)
| Method | Endpoint | Keterangan | Akses |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/cart` | Ambil item keranjang belanja user | Bearer Token |
| `POST` | `/api/v1/cart` | Tambah produk ke keranjang `{ product_id, quantity }` | Bearer Token |
| `PUT` | `/api/v1/cart/:id` | Ubah jumlah kuantitas `{ quantity }` | Bearer Token |
| `DELETE`| `/api/v1/cart/:id` | Hapus item dari keranjang | Bearer Token |
| `DELETE`| `/api/v1/cart` | Kosongkan seluruh keranjang | Bearer Token |

### 5. Pesanan & Checkout (`/api/v1/orders`)
| Method | Endpoint | Keterangan | Akses |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/orders/checkout` | Checkout isi keranjang `{ shipping_address, payment_method }` | Bearer Token |
| `GET` | `/api/v1/orders/my-orders` | Riwayat pesanan pembeli | Bearer Token |
| `GET` | `/api/v1/orders/seller` | Pesanan masuk berisi produk milik penjual | UMKM |
| `PUT` | `/api/v1/orders/seller-items/:itemId/status` | Proses, kirim, selesaikan, atau batalkan item pesanan | UMKM |
| `GET` | `/api/v1/orders/:id` | Detail pesanan & item belanja | Bearer Token |
| `PUT` | `/api/v1/orders/:id/status`| Override status seluruh pesanan | Admin Token |

Saat server lokal dijalankan, kolom status toko dan status item pesanan ditambahkan otomatis bila belum tersedia. Untuk deployment serverless, jalankan migrasi berikut sekali pada database sebelum deploy:

```sql
ALTER TABLE users
  ADD COLUMN is_store_open BOOLEAN NOT NULL DEFAULT TRUE;

ALTER TABLE order_items
  ADD COLUMN seller_status VARCHAR(20) NOT NULL DEFAULT 'pending';
```
