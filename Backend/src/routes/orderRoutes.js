const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const { verifyToken, isUmkm } = require('../middlewares/auth');

router.use(verifyToken);

// Customer Checkout & History
router.post('/checkout', orderController.checkout);
router.get('/my-orders', orderController.getMyOrders);
router.get('/:id', orderController.getOrderDetail);

// Penjual / UMKM update status
router.put('/:id/status', isUmkm, orderController.updateOrderStatus);

module.exports = router;
