const dotenv = require('dotenv');
dotenv.config();

const { Sequelize } = require('sequelize');
const app = require('./src/app');
const { sequelize, Category } = require('./src/models');

const PORT = process.env.PORT || 5000;

const ensureColumn = async (table, column, definition) => {
  const queryInterface = sequelize.getQueryInterface();
  const columns = await queryInterface.describeTable(table);
  if (!Object.prototype.hasOwnProperty.call(columns, column)) {
    await queryInterface.addColumn(table, column, definition);
  }
};

// Fungsi inisialisasi server & database
const startServer = async () => {
  try {
    // 1. Uji koneksi ke database MySQL (Aiven)
    await sequelize.authenticate();
    console.log('✅ Berhasil terhubung ke database MySQL Aiven (Bhafa Tech)!');

    // 2. Sinkronisasi Model ke Tabel MySQL (tanpa menghapus data yang ada)
    await sequelize.sync();
    await ensureColumn('users', 'is_store_open', {
      type: Sequelize.BOOLEAN,
      allowNull: false,
      defaultValue: true,
    });
    await ensureColumn('order_items', 'seller_status', {
      type: Sequelize.STRING(20),
      allowNull: false,
      defaultValue: 'pending',
    });
    console.log('✅ Semua model/tabel MySQL berhasil disinkronisasi.');

    // 3. Auto-seed Kategori Default Bhafa Tech jika tabel masih kosong
    const categoryCount = await Category.count();
    if (categoryCount === 0) {
      await Category.bulkCreate([
        { name: 'Sparepart PC (RAM, SSD, VGA, PSU)', image: 'sparepart-pc.jpg' },
        { name: 'Sparepart Laptop (Baterai, Charger, LCD)', image: 'sparepart-laptop.jpg' },
        { name: 'Aksesoris & Perlengkapan Komputer (Mouse, Keyboard, dll.)', image: 'aksesoris-komputer.jpg' },
      ]);
      console.log('🌱 Data awal (seed) 3 kategori Bhafa Tech berhasil ditambahkan!');
    }

    // 4. Jalankan Server
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Server backend Bhafa Tech berjalan di http://localhost:${PORT}`);
      console.log(`📱 Untuk emulator Android, gunakan alamat: http://10.0.2.2:${PORT}`);
    });
  } catch (error) {
    console.error('❌ Gagal menyalakan server atau koneksi MySQL error:');
    console.error(error.message);
    console.log('\n💡 Tips:');
    console.log('1. Pastikan service MySQL Aiven dalam status Running.');
    console.log('2. Pastikan kredensial DB_HOST, DB_PORT, DB_USER, dan DB_PASSWORD di file .env sudah sesuai.');
  }
};

startServer();
