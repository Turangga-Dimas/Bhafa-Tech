const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const { verifyToken, isUmkm, isAdmin } = require('../middlewares/auth');

router.use(verifyToken);

// Customer Checkout & History
router.post('/checkout', orderController.checkout);
router.get('/my-orders', orderController.getMyOrders);
router.get('/seller', isUmkm, orderController.getSellerOrders);
router.put('/seller-items/:itemId/status', isUmkm, orderController.updateSellerItemStatus);
router.get('/:id', orderController.getOrderDetail);

// Only admins can override the whole order status.
router.put('/:id/status', isAdmin, orderController.updateOrderStatus);

module.exports = router;
