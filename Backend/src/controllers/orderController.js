const { sequelize, Order, OrderItem, Cart, Product, User } = require('../models');

// 1. Checkout (Membuat Pesanan dari Keranjang)
exports.checkout = async (req, res, next) => {
  const transaction = await sequelize.transaction();

  try {
    const { shipping_address, payment_method, shipping_cost } = req.body;

    if (!shipping_address) {
      await transaction.rollback();
      return res.status(400).json({
        success: false,
        message: 'Alamat pengiriman wajib diisi!',
      });
    }

    // Ambil semua item di keranjang user
    const cartItems = await Cart.findAll({
      where: { user_id: req.user.id },
      include: [{
        model: Product,
        as: 'product',
        include: [{ model: User, as: 'seller' }],
      }],
      transaction,
    });

    if (cartItems.length === 0) {
      await transaction.rollback();
      return res.status(400).json({
        success: false,
        message: 'Keranjang belanja masih kosong!',
      });
    }

    // Validasi stok dan hitung total harga
    let totalPrice = 0;
    for (const item of cartItems) {
      if (!item.product) {
        await transaction.rollback();
        return res.status(400).json({
          success: false,
          message: 'Terdapat produk yang sudah tidak tersedia!',
        });
      }

      if (!item.product.seller?.is_store_open) {
        await transaction.rollback();
        return res.status(400).json({
          success: false,
          message: `Toko untuk produk "${item.product.name}" sedang tutup.`,
        });
      }

      if (item.product.stock < item.quantity) {
        await transaction.rollback();
        return res.status(400).json({
          success: false,
          message: `Stok produk "${item.product.name}" tidak mencukupi!`,
        });
      }

      totalPrice += parseFloat(item.product.price) * item.quantity;
    }

    const shipCost = parseFloat(shipping_cost) || 15000; // Default flat rate ongkir lokal
    const grandTotal = totalPrice + shipCost;

    // Generate Invoice Number (e.g. INV-20261117-9821)
    const today = new Date().toISOString().slice(0, 10).replace(/-/g, '');
    const randomNum = Math.floor(1000 + Math.random() * 9000);
    const invoiceNumber = `INV-${today}-${randomNum}`;

    // 1. Buat record Order
    const newOrder = await Order.create(
      {
        user_id: req.user.id,
        invoice_number: invoiceNumber,
        total_price: totalPrice,
        shipping_cost: shipCost,
        grand_total: grandTotal,
        shipping_address,
        payment_method: payment_method || 'COD',
        status: 'pending',
      },
      { transaction }
    );

    // 2. Buat record OrderItems & kurangi stok produk
    for (const item of cartItems) {
      await OrderItem.create(
        {
          order_id: newOrder.id,
          product_id: item.product_id,
          quantity: item.quantity,
          price: item.product.price,
        },
        { transaction }
      );

      // Kurangi stok produk
      await item.product.decrement('stock', {
        by: item.quantity,
        transaction,
      });
    }

    // 3. Kosongkan keranjang belanja
    await Cart.destroy({
      where: { user_id: req.user.id },
      transaction,
    });

    await transaction.commit();

    res.status(201).json({
      success: true,
      message: 'Checkout berhasil dibuat!',
      data: newOrder,
    });
  } catch (error) {
    await transaction.rollback();
    next(error);
  }
};

// 2. Ambil riwayat pesanan saya (Customer)
exports.getMyOrders = async (req, res, next) => {
  try {
    const orders = await Order.findAll({
      where: { user_id: req.user.id },
      include: [
        {
          model: OrderItem,
          as: 'items',
          include: [
            {
              model: Product,
              as: 'product',
              attributes: ['id', 'name', 'image', 'price'],
            },
          ],
        },
      ],
      order: [['created_at', 'DESC']],
    });

    res.status(200).json({
      success: true,
      data: orders,
    });
  } catch (error) {
    next(error);
  }
};

exports.getSellerOrders = async (req, res, next) => {
  try {
    const sellerId = req.user.role === 'admin' ? undefined : req.user.id;
    const orders = await Order.findAll({
      include: [
        {
          model: User,
          as: 'user',
          attributes: ['id', 'name', 'email', 'phone'],
        },
        {
          model: OrderItem,
          as: 'items',
          required: true,
          include: [
            {
              model: Product,
              as: 'product',
              required: true,
              ...(sellerId ? { where: { user_id: sellerId } } : {}),
              attributes: ['id', 'user_id', 'name', 'image', 'price'],
            },
          ],
        },
      ],
      order: [['created_at', 'DESC']],
    });

    res.status(200).json({ success: true, data: orders });
  } catch (error) {
    next(error);
  }
};

// 3. Ambil detail satu pesanan
exports.getOrderDetail = async (req, res, next) => {
  try {
    const { id } = req.params;
    const sellerId = req.user.role === 'umkm' ? req.user.id : undefined;

    const order = await Order.findByPk(id, {
      include: [
        {
          model: User,
          as: 'user',
          attributes: ['id', 'name', 'email', 'phone'],
        },
        {
          model: OrderItem,
          as: 'items',
          required: Boolean(sellerId),
          include: [
            {
              model: Product,
              as: 'product',
              ...(sellerId ? { where: { user_id: sellerId } } : {}),
              attributes: ['id', 'user_id', 'name', 'image', 'price'],
            },
          ],
        },
      ],
    });

    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan!',
      });
    }

    const ownsSellerItems = order.items?.some(
      (item) => item.product?.user_id === req.user.id
    );
    if (
      order.user_id !== req.user.id &&
      req.user.role !== 'admin' &&
      !ownsSellerItems
    ) {
      return res.status(403).json({
        success: false,
        message: 'Akses ditolak!',
      });
    }

    res.status(200).json({
      success: true,
      data: order,
    });
  } catch (error) {
    next(error);
  }
};

// 4. Update status pesanan (UMKM / Admin)
exports.updateOrderStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['pending', 'paid', 'processing', 'shipped', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: `Status tidak valid! Pilihan: ${validStatuses.join(', ')}`,
      });
    }

    const order = await Order.findByPk(id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan!',
      });
    }

    order.status = status;
    await order.save();

    res.status(200).json({
      success: true,
      message: `Status pesanan berhasil diubah menjadi "${status}"!`,
      data: order,
    });
  } catch (error) {
    next(error);
  }
};

exports.updateSellerItemStatus = async (req, res, next) => {
  const transaction = await sequelize.transaction();

  try {
    const { itemId } = req.params;
    const { status } = req.body;
    const allowedTransitions = {
      pending: ['processing', 'cancelled'],
      processing: ['shipped', 'cancelled'],
      shipped: ['completed'],
      completed: [],
      cancelled: [],
    };

    const item = await OrderItem.findByPk(itemId, {
      include: [{ model: Product, as: 'product' }],
      transaction,
      lock: transaction.LOCK.UPDATE,
    });

    if (!item) {
      await transaction.rollback();
      return res.status(404).json({
        success: false,
        message: 'Item pesanan tidak ditemukan!',
      });
    }

    if (req.user.role !== 'admin' && item.product?.user_id !== req.user.id) {
      await transaction.rollback();
      return res.status(403).json({
        success: false,
        message: 'Anda tidak memiliki akses ke item pesanan ini.',
      });
    }

    if (!allowedTransitions[item.seller_status]?.includes(status)) {
      await transaction.rollback();
      return res.status(400).json({
        success: false,
        message: `Perubahan status dari "${item.seller_status}" ke "${status}" tidak diizinkan.`,
      });
    }

    await item.update({ seller_status: status }, { transaction });
    if (status === 'cancelled') {
      await item.product.increment('stock', {
        by: item.quantity,
        transaction,
      });
    }

    const allItems = await OrderItem.findAll({
      where: { order_id: item.order_id },
      attributes: ['seller_status'],
      transaction,
    });
    const activeStatuses = allItems
      .map((orderItem) => orderItem.seller_status || 'pending')
      .filter((itemStatus) => itemStatus !== 'cancelled');

    let orderStatus = 'cancelled';
    if (activeStatuses.length > 0) {
      const progress = ['pending', 'processing', 'shipped', 'completed'];
      orderStatus = activeStatuses.reduce((slowest, itemStatus) =>
        progress.indexOf(itemStatus) < progress.indexOf(slowest)
          ? itemStatus
          : slowest
      );
    }

    const order = await Order.findByPk(item.order_id, { transaction });
    await order.update({ status: orderStatus }, { transaction });
    await transaction.commit();

    res.status(200).json({
      success: true,
      message: `Status item pesanan diubah menjadi "${status}".`,
      data: { item_id: item.id, seller_status: status, order_status: orderStatus },
    });
  } catch (error) {
    await transaction.rollback();
    next(error);
  }
};
