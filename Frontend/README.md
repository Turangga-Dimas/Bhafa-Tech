# 📱 Frontend Mobile E-Commerce UMKM (Flutter)

Aplikasi mobile berbasis **Flutter** untuk platform e-commerce produk UMKM lokal, terintegrasi penuh dengan REST API Express.js & MySQL.

---

## ✨ Fitur-Fitur Aplikasi
1. **Autentikasi & Role Switcher**:
   - Register akun dengan pilihan role: **Pembeli (Customer)** atau **Penjual (UMKM)**.
   - Login dengan JWT Token & auto-login (disimpan di SharedPreferences).
2. **Katalog Produk & Kategori**:
   - Filter produk berdasarkan kategori UMKM (Kuliner, Kerajinan, Fashion/Batik, Herbal).
   - Pencarian real-time nama produk.
   - Banner apresiasi produk lokal nusantara.
3. **Detail Produk & Belanja**:
   - Foto produk, harga Rupiah, stok, berat produk (gram), badge toko UMKM terverifikasi.
   - Pilihan jumlah kuantitas, tombol "+ Keranjang" dan "Beli Sekarang".
4. **Keranjang Belanja (Cart)**:
   - Tambah/kurang kuantitas item, hapus item, dan hitung subtotal otomatis.
5. **Checkout & Pesanan**:
   - Input alamat pengiriman tujuan.
   - Pilihan metode bayar: COD (Bayar di Tempat), QRIS UMKM, dan Transfer Bank.
   - Pembuatan nomor invoice unik dan status pesanan real-time.
6. **Kelola Toko (Khusus Role UMKM)**:
   - Daftar produk yang dijual oleh toko saya.
   - Tambah produk baru dengan upload foto langsung dari galeri HP via `image_picker`.
   - Hapus produk toko.
7. **Pengaturan Host Fleksibel**:
   - Tombol ganti IP host server di layar Login dan Profil sehingga mudah dihubungkan baik via Android Emulator (`10.0.2.2:5000`) maupun HP fisik lewat Wi-Fi (`192.168.x.x:5000`).

---

## 🚀 Cara Menjalankan Aplikasi

### 1. Pastikan Backend Sudah Menyala
Buka terminal di folder `Backend` dan jalankan:
```bash
npm run dev
```

### 2. Jalankan Frontend Flutter
Buka terminal di folder `frontend_umkm`:

* **Jika menggunakan Emulator Android Studio**:
  ```bash
  flutter run
  ```
  *(Host default sudah otomatis mengarah ke `10.0.2.2:5000`)*.

* **Jika menggunakan HP Fisik (USB Debugging / Wi-Fi)**:
  1. Hubungkan HP ke laptop (pastikan satu jaringan Wi-Fi).
  2. Buka aplikasi, di layar login klik ikon **Settings (⚙️)** di pojok kanan atas.
  3. Masukkan IP laptop Anda, contoh: `192.168.1.15:5000`, lalu klik **Simpan**.
  4. Jalankan:
     ```bash
     flutter run
     ```

---

## 📦 Cara Build Menjadi File APK (Siap Install di HP)
Jalankan perintah berikut di folder `frontend_umkm`:
```bash
# Build APK Debug (cepat untuk demo/testing)
flutter build apk --debug

# Atau Build APK Release
flutter build apk --release
```
File APK yang dihasilkan akan berada di:
`frontend_umkm/build/app/outputs/flutter-apk/app-release.apk` (atau `app-debug.apk`).
Tinggal kirim file APK tersebut ke HP Android Anda dan install!
