const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { verifyToken, isUmkm } = require('../middlewares/auth');

// Endpoint publik
router.post('/register', authController.register);
router.post('/login', authController.login);

// Endpoint terproteksi token
router.get('/profile', verifyToken, authController.getProfile);
router.put('/profile', verifyToken, authController.updateProfile);
router.put('/store-status', verifyToken, isUmkm, authController.setStoreStatus);

module.exports = router;
