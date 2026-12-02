const dotenv = require('dotenv');
dotenv.config();

const app = require('./src/app');
const { sequelize, Category } = require('./src/models');

const PORT = process.env.PORT || 5000;

// Fungsi inisialisasi server & database
const startServer = async () => {
  try {
    // 1. Uji koneksi ke database PostgreSQL
    await sequelize.authenticate();
    console.log('✅ Berhasil terhubung ke database PostgreSQL (umkm_project_akhir)!');

    // 2. Sinkronisasi Model ke Tabel PostgreSQL (tanpa menghapus data yang ada)
    await sequelize.sync();
    console.log('✅ Semua model/tabel PostgreSQL berhasil disinkronisasi.');

    // 3. Auto-seed Kategori Default jika tabel masih kosong
    const categoryCount = await Category.count();
    if (categoryCount === 0) {
      await Category.bulkCreate([
        { name: 'Kuliner & Minuman Tradisional', image: 'kuliner.jpg' },
        { name: 'Kerajinan Tangan & Anyaman', image: 'craft.jpg' },
        { name: 'Fashion & Batik Nusantara', image: 'fashion.jpg' },
        { name: 'Herbal, Madu & Pertanian', image: 'herbal.jpg' },
      ]);
      console.log('🌱 Data awal (seed) kategori UMKM berhasil ditambahkan!');
    }

    // 4. Jalankan Server
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Server backend berjalan di http://localhost:${PORT}`);
      console.log(`📱 Untuk emulator Android, gunakan alamat: http://10.0.2.2:${PORT}`);
    });
  } catch (error) {
    console.error('❌ Gagal menyalakan server atau koneksi PostgreSQL error:');
    console.error(error.message);
    console.log('\n💡 Tips:');
    console.log('1. Pastikan service PostgreSQL sudah aktif.');
    console.log('2. Pastikan database "umkm_project_akhir" dan password di file .env sudah sesuai.');
  }
};

startServer();
