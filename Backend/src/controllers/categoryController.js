const { Category, Product } = require('../models');

// 1. Ambil semua kategori
exports.getAllCategories = async (req, res, next) => {
  try {
    const categories = await Category.findAll({
      order: [['name', 'ASC']],
    });

    res.status(200).json({
      success: true,
      data: categories,
    });
  } catch (error) {
    next(error);
  }
};

// 2. Ambil detail kategori beserta produknya
exports.getCategoryById = async (req, res, next) => {
  try {
    const { id } = req.params;

    const category = await Category.findByPk(id, {
      include: [
        {
          model: Product,
          as: 'products',
        },
      ],
    });

    if (!category) {
      return res.status(404).json({
        success: false,
        message: 'Kategori tidak ditemukan!',
      });
    }

    res.status(200).json({
      success: true,
      data: category,
    });
  } catch (error) {
    next(error);
  }
};

// 3. Tambah kategori baru
exports.createCategory = async (req, res, next) => {
  try {
    const { name, image } = req.body;
    const normalizedName = typeof name === 'string' ? name.trim() : '';

    if (!normalizedName) {
      return res.status(400).json({
        success: false,
        message: 'Nama kategori wajib diisi!',
      });
    }

    const existingCategory = await Category.findOne({
      where: { name: normalizedName },
    });
    if (existingCategory) {
      return res.status(409).json({
        success: false,
        message: 'Nama kategori sudah digunakan!',
      });
    }

    const category = await Category.create({
      name: normalizedName,
      image: typeof image === 'string' ? image : null,
    });

    res.status(201).json({
      success: true,
      message: 'Kategori berhasil ditambahkan!',
      data: category,
    });
  } catch (error) {
    next(error);
  }
};
