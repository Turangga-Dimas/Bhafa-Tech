const express = require('express');
const cors = require('cors');
const path = require('path');

// Import rute
const authRoutes = require('./routes/authRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const productRoutes = require('./routes/productRoutes');
const cartRoutes = require('./routes/cartRoutes');
const orderRoutes = require('./routes/orderRoutes');
const errorHandler = require('./middlewares/errorHandler');

const app = express();

// Middleware Global
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Akses Static File Gambar Produk untuk Mobile App
// URL akses: http://localhost:5000/uploads/products/<nama_file>
const uploadsPath = process.env.VERCEL
  ? path.join('/tmp', 'uploads')
  : path.join(__dirname, '../uploads');
app.use('/uploads', express.static(uploadsPath));

// Health Check / Root Endpoint
app.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Backend API E-Commerce Bhafa Tech Siap Digunakan! 🚀',
    version: '1.0.0',
    documentation: '/api/v1',
  });
});

// Registrasi Route API (v1)
app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/categories', categoryRoutes);
app.use('/api/v1/products', productRoutes);
app.use('/api/v1/cart', cartRoutes);
app.use('/api/v1/orders', orderRoutes);

// 404 Handler untuk route yang tidak ditemukan
app.use((req, res, next) => {
  res.status(404).json({
    success: false,
    message: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan!`,
  });
});

// Global Central Error Handler
app.use(errorHandler);

module.exports = app;
