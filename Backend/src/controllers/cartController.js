const { Cart, Product, User } = require('../models');

// 1. Ambil isi keranjang belanja user
exports.getCart = async (req, res, next) => {
  try {
    const cartItems = await Cart.findAll({
      where: { user_id: req.user.id },
      include: [
        {
          model: Product,
          as: 'product',
          include: [
            {
              model: User,
              as: 'seller',
              attributes: ['id', 'store_name', 'is_store_open'],
            },
          ],
        },
      ],
    });

    // Hitung estimasi subtotal
    let subtotal = 0;
    cartItems.forEach((item) => {
      if (item.product) {
        subtotal += parseFloat(item.product.price) * item.quantity;
      }
    });

    res.status(200).json({
      success: true,
      subtotal,
      total_items: cartItems.length,
      data: cartItems,
    });
  } catch (error) {
    next(error);
  }
};

// 2. Tambah item ke keranjang
exports.addToCart = async (req, res, next) => {
  try {
    const { product_id, quantity } = req.body;
    const qty = parseInt(quantity, 10) || 1;

    if (!product_id) {
      return res.status(400).json({
        success: false,
        message: 'Product ID wajib disertakan!',
      });
    }

    const product = await Product.findByPk(product_id);
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan!',
      });
    }

    const seller = await User.findByPk(product.user_id);
    if (!seller || !seller.is_store_open) {
      return res.status(400).json({
        success: false,
        message: 'Toko penjual sedang tutup. Produk tidak bisa dipesan.',
      });
    }

    if (product.stock < qty) {
      return res.status(400).json({
        success: false,
        message: `Stok produk tidak mencukupi (Tersisa: ${product.stock})!`,
      });
    }

    // Cek apakah item sudah ada di keranjang
    let cartItem = await Cart.findOne({
      where: {
        user_id: req.user.id,
        product_id,
      },
    });

    if (cartItem) {
      const newQty = cartItem.quantity + qty;
      if (product.stock < newQty) {
        return res.status(400).json({
          success: false,
          message: `Stok produk tidak mencukupi untuk jumlah tersebut!`,
        });
      }
      cartItem.quantity = newQty;
      await cartItem.save();
    } else {
      cartItem = await Cart.create({
        user_id: req.user.id,
        product_id,
        quantity: qty,
      });
    }

    res.status(200).json({
      success: true,
      message: 'Produk berhasil ditambahkan ke keranjang!',
      data: cartItem,
    });
  } catch (error) {
    next(error);
  }
};

// 3. Update jumlah (quantity) item di keranjang
exports.updateCartItem = async (req, res, next) => {
  try {
    const { id } = req.params; // Cart ID
    const { quantity } = req.body;

    if (!quantity || quantity < 1) {
      return res.status(400).json({
        success: false,
        message: 'Jumlah minimal adalah 1!',
      });
    }

    const cartItem = await Cart.findOne({
      where: { id, user_id: req.user.id },
      include: [{
        model: Product,
        as: 'product',
        include: [{ model: User, as: 'seller', attributes: ['is_store_open'] }],
      }],
    });

    if (!cartItem) {
      return res.status(404).json({
        success: false,
        message: 'Item keranjang tidak ditemukan!',
      });
    }

    if (cartItem.product.stock < quantity) {
      return res.status(400).json({
        success: false,
        message: `Stok hanya tersedia ${cartItem.product.stock}!`,
      });
    }

    if (!cartItem.product.seller?.is_store_open) {
      return res.status(400).json({
        success: false,
        message: 'Toko penjual sedang tutup. Produk tidak bisa dipesan.',
      });
    }

    cartItem.quantity = quantity;
    await cartItem.save();

    res.status(200).json({
      success: true,
      message: 'Jumlah item berhasil diperbarui!',
      data: cartItem,
    });
  } catch (error) {
    next(error);
  }
};

// 4. Hapus satu item dari keranjang
exports.removeFromCart = async (req, res, next) => {
  try {
    const { id } = req.params;

    const cartItem = await Cart.findOne({
      where: { id, user_id: req.user.id },
    });

    if (!cartItem) {
      return res.status(404).json({
        success: false,
        message: 'Item tidak ditemukan di keranjang!',
      });
    }

    await cartItem.destroy();

    res.status(200).json({
      success: true,
      message: 'Item berhasil dihapus dari keranjang!',
    });
  } catch (error) {
    next(error);
  }
};

// 5. Kosongkan keranjang
exports.clearCart = async (req, res, next) => {
  try {
    await Cart.destroy({
      where: { user_id: req.user.id },
    });

    res.status(200).json({
      success: true,
      message: 'Keranjang belanja berhasil dikosongkan!',
    });
  } catch (error) {
    next(error);
  }
};
