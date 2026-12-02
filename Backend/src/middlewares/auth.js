const jwt = require('jsonwebtoken');

const verifyToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.startsWith('Bearer ')
    ? authHeader.split(' ')[1]
    : null;

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Akses ditolak! Token tidak ditemukan.',
    });
  }

  try {
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET || 'rahasia_super_aman_projek_akhir_umkm_2026'
    );
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(403).json({
      success: false,
      message: 'Token tidak valid atau sudah kedaluwarsa.',
    });
  }
};

// Khusus endpoint Admin / Pemilik Toko Bhafa Tech
const isUmkm = (req, res, next) => {
  if (req.user && (req.user.role === 'umkm' || req.user.role === 'admin')) {
    next();
  } else {
    return res.status(403).json({
      success: false,
      message: 'Akses dibatasi hanya untuk Admin Bhafa Tech!',
    });
  }
};

// Khusus endpoint Admin
const isAdmin = (req, res, next) => {
  if (req.user && req.user.role === 'admin') {
    next();
  } else {
    return res.status(403).json({
      success: false,
      message: 'Akses dibatasi hanya untuk Admin!',
    });
  }
};

module.exports = {
  verifyToken,
  isUmkm,
  isAdmin,
};
