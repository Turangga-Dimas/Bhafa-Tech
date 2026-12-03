const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { User } = require('../models');

// 1. Register customer or seller; admin accounts are provisioned privately.
exports.register = async (req, res, next) => {
  try {
    const {
      name,
      email,
      password,
      phone,
      address,
      role = 'customer',
      store_name,
      store_description,
    } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama, email, dan password wajib diisi!',
      });
    }

    if (!['customer', 'umkm'].includes(role)) {
      return res.status(400).json({
        success: false,
        message: 'Jenis akun tidak valid. Pilih customer atau penjual.',
      });
    }

    const normalizedStoreName =
      typeof store_name === 'string' ? store_name.trim() : '';
    if (role === 'umkm' && !normalizedStoreName) {
      return res.status(400).json({
        success: false,
        message: 'Nama toko wajib diisi untuk akun penjual!',
      });
    }

    // Cek apakah email sudah terdaftar
    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'Email sudah digunakan oleh akun lain!',
      });
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    const newUser = await User.create({
      name,
      email,
      password: hashedPassword,
      phone,
      address,
      role,
      store_name: role === 'umkm' ? normalizedStoreName : null,
      store_description:
        role === 'umkm' && typeof store_description === 'string'
          ? store_description.trim() || null
          : null,
    });

    res.status(201).json({
      success: true,
      message:
        role === 'umkm'
          ? 'Pendaftaran penjual berhasil! Silakan login.'
          : 'Registrasi berhasil! Silakan login.',
      data: {
        id: newUser.id,
        name: newUser.name,
        email: newUser.email,
        role: newUser.role,
        store_name: newUser.store_name,
        is_store_open: newUser.is_store_open,
      },
    });
  } catch (error) {
    if (error.name === 'SequelizeUniqueConstraintError') {
      return res.status(409).json({
        success: false,
        message: 'Email sudah digunakan oleh akun lain!',
      });
    }
    next(error);
  }
};

// 2. Login User
exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan password harus diisi!',
      });
    }

    const user = await User.findOne({ where: { email } });
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah!',
      });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah!',
      });
    }

    // Buat JWT Token
    const payload = {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
    };

    const token = jwt.sign(
      payload,
      process.env.JWT_SECRET || 'rahasia_super_aman_projek_akhir_umkm_2026',
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );

    res.status(200).json({
      success: true,
      message: 'Login berhasil!',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        phone: user.phone,
        address: user.address,
        store_name: user.store_name,
        is_store_open: user.is_store_open,
      },
    });
  } catch (error) {
    next(error);
  }
};

// 3. Get User Profile (Token Required)
exports.getProfile = async (req, res, next) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ['password'] },
    });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan!',
      });
    }

    res.status(200).json({
      success: true,
      data: user,
    });
  } catch (error) {
    next(error);
  }
};

// 4. Update User Profile
exports.updateProfile = async (req, res, next) => {
  try {
    const { name, phone, address, store_name, store_description } = req.body;

    const user = await User.findByPk(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan!',
      });
    }

    const updatedName =
      name === undefined ? user.name : typeof name === 'string' ? name.trim() : '';
    if (!updatedName) {
      return res.status(400).json({
        success: false,
        message: 'Nama wajib diisi!',
      });
    }

    const updates = { name: updatedName };
    if (phone !== undefined) {
      updates.phone = typeof phone === 'string' ? phone.trim() || null : null;
    }
    if (address !== undefined) {
      updates.address =
        typeof address === 'string' ? address.trim() || null : null;
    }
    if (user.role === 'umkm' || user.role === 'admin') {
      if (store_name !== undefined) {
        const updatedStoreName =
          typeof store_name === 'string' ? store_name.trim() : '';
        if (!updatedStoreName) {
          return res.status(400).json({
            success: false,
            message: 'Nama toko wajib diisi!',
          });
        }
        updates.store_name = updatedStoreName;
      }
      if (store_description !== undefined) {
        updates.store_description =
          typeof store_description === 'string'
            ? store_description.trim() || null
            : null;
      }
    }

    await user.update(updates);

    res.status(200).json({
      success: true,
      message: 'Profil berhasil diperbarui!',
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        address: user.address,
        role: user.role,
        store_name: user.store_name,
        store_description: user.store_description,
        is_store_open: user.is_store_open,
      },
    });
  } catch (error) {
    next(error);
  }
};

exports.setStoreStatus = async (req, res, next) => {
  try {
    const { is_store_open } = req.body;
    if (typeof is_store_open !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Status toko harus berupa true atau false.',
      });
    }

    const user = await User.findByPk(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan!',
      });
    }

    await user.update({ is_store_open });
    res.status(200).json({
      success: true,
      message: is_store_open ? 'Toko berhasil dibuka.' : 'Toko berhasil ditutup.',
      data: { is_store_open: user.is_store_open },
    });
  } catch (error) {
    next(error);
  }
};
