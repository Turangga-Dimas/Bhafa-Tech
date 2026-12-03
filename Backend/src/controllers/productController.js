const { Op } = require('sequelize');
const { Product, User, Category } = require('../models');
const fs = require('fs');
const path = require('path');

// 1. Ambil semua produk (Support filter search & kategori untuk App Mobile)
exports.getAllProducts = async (req, res, next) => {
  try {
    const { search, category_id } = req.query;
    const condition = {};

    if (search) {
      const searchOp = process.env.DB_DIALECT === 'postgres' ? Op.iLike : Op.like;
      condition.name = { [searchOp]: `%${search}%` };
    }

    if (category_id) {
      condition.category_id = category_id;
    }

    const products = await Product.findAll({
      where: condition,
      include: [
        {
          model: User,
          as: 'seller',
          attributes: ['id', 'name', 'store_name', 'phone', 'address', 'is_store_open'],
        },
        {
          model: Category,
          as: 'category',
          attributes: ['id', 'name'],
        },
      ],
      order: [['created_at', 'DESC']],
    });

    res.status(200).json({
      success: true,
      count: products.length,
      data: products,
    });
  } catch (error) {
    next(error);
  }
};

// 2. Ambil detail satu produk
exports.getProductById = async (req, res, next) => {
  try {
    const { id } = req.params;

    const product = await Product.findByPk(id, {
      include: [
        {
          model: User,
          as: 'seller',
          attributes: ['id', 'name', 'store_name', 'phone', 'address', 'is_store_open'],
        },
        {
          model: Category,
          as: 'category',
          attributes: ['id', 'name'],
        },
      ],
    });

    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan!',
      });
    }

    res.status(200).json({
      success: true,
      data: product,
    });
  } catch (error) {
    next(error);
  }
};

// 3. Tambah produk baru (Khusus Role UMKM)
exports.createProduct = async (req, res, next) => {
  try {
    const { category_id, name, description, price, stock, weight } = req.body;

    if (!category_id || !name || !price || stock === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Kategori, nama produk, harga, dan stok wajib diisi!',
      });
    }

    // Nama file jika ada upload gambar
    const image = req.file ? req.file.filename : null;

    const newProduct = await Product.create({
      user_id: req.user.id,
      category_id,
      name,
      description,
      price,
      stock,
      weight: weight || 200,
      image,
    });

    res.status(201).json({
      success: true,
      message: 'Produk UMKM berhasil ditambahkan!',
      data: newProduct,
    });
  } catch (error) {
    next(error);
  }
};

// 4. Update produk (Khusus Pemilik Toko / Admin)
exports.updateProduct = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { category_id, name, description, price, stock, weight } = req.body;

    const product = await Product.findByPk(id);
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan!',
      });
    }

    // Cek kepemilikan produk jika bukan admin
    if (req.user.role !== 'admin' && product.user_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Anda tidak memiliki hak untuk mengedit produk ini!',
      });
    }

    let image = product.image;
    if (req.file) {
      // Hapus gambar lama jika ada
      if (product.image) {
        const oldImagePath = path.join(__dirname, '../../uploads/products', product.image);
        if (fs.existsSync(oldImagePath)) {
          fs.unlinkSync(oldImagePath);
        }
      }
      image = req.file.filename;
    }

    await product.update({
      category_id: category_id || product.category_id,
      name: name || product.name,
      description: description !== undefined ? description : product.description,
      price: price || product.price,
      stock: stock !== undefined ? stock : product.stock,
      weight: weight || product.weight,
      image,
    });

    res.status(200).json({
      success: true,
      message: 'Produk berhasil diperbarui!',
      data: product,
    });
  } catch (error) {
    next(error);
  }
};

// 5. Hapus produk
exports.deleteProduct = async (req, res, next) => {
  try {
    const { id } = req.params;

    const product = await Product.findByPk(id);
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan!',
      });
    }

    if (req.user.role !== 'admin' && product.user_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Anda tidak memiliki hak untuk menghapus produk ini!',
      });
    }

    // Hapus file gambar jika ada
    if (product.image) {
      const oldImagePath = path.join(__dirname, '../../uploads/products', product.image);
      if (fs.existsSync(oldImagePath)) {
        fs.unlinkSync(oldImagePath);
      }
    }

    await product.destroy();

    res.status(200).json({
      success: true,
      message: 'Produk berhasil dihapus!',
    });
  } catch (error) {
    next(error);
  }
};

// 6. Ambil daftar produk milik toko saya (UMKM Login)
exports.getMyProducts = async (req, res, next) => {
  try {
    const products = await Product.findAll({
      where: { user_id: req.user.id },
      include: [
        {
          model: Category,
          as: 'category',
          attributes: ['id', 'name'],
        },
      ],
      order: [['created_at', 'DESC']],
    });

    res.status(200).json({
      success: true,
      data: products,
    });
  } catch (error) {
    next(error);
  }
};
