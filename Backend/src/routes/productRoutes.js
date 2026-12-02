const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { verifyToken, isUmkm } = require('../middlewares/auth');
const upload = require('../middlewares/upload');

// Publik (bisa diakses aplikasi mobile customer)
router.get('/', productController.getAllProducts);
router.get('/detail/:id', productController.getProductById);

// Khusus UMKM (Penjual)
router.get('/my-products', verifyToken, isUmkm, productController.getMyProducts);
router.post('/', verifyToken, isUmkm, upload.single('image'), productController.createProduct);
router.put('/:id', verifyToken, isUmkm, upload.single('image'), productController.updateProduct);
router.delete('/:id', verifyToken, isUmkm, productController.deleteProduct);

module.exports = router;
