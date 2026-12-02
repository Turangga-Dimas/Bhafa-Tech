const sequelize = require('../config/database');
const User = require('./User');
const Category = require('./Category');
const Product = require('./Product');
const Cart = require('./Cart');
const Order = require('./Order');
const OrderItem = require('./OrderItem');

// 1. Relasi User (Penjual / UMKM) & Product
User.hasMany(Product, { foreignKey: 'user_id', as: 'products' });
Product.belongsTo(User, { foreignKey: 'user_id', as: 'seller' });

// 2. Relasi Category & Product
Category.hasMany(Product, { foreignKey: 'category_id', as: 'products' });
Product.belongsTo(Category, { foreignKey: 'category_id', as: 'category' });

// 3. Relasi Cart
User.hasMany(Cart, { foreignKey: 'user_id', as: 'cart_items' });
Cart.belongsTo(User, { foreignKey: 'user_id', as: 'user' });

Product.hasMany(Cart, { foreignKey: 'product_id', as: 'cart_items' });
Cart.belongsTo(Product, { foreignKey: 'product_id', as: 'product' });

// 4. Relasi Order & OrderItem
User.hasMany(Order, { foreignKey: 'user_id', as: 'orders' });
Order.belongsTo(User, { foreignKey: 'user_id', as: 'user' });

Order.hasMany(OrderItem, { foreignKey: 'order_id', as: 'items' });
OrderItem.belongsTo(Order, { foreignKey: 'order_id', as: 'order' });

Product.hasMany(OrderItem, { foreignKey: 'product_id', as: 'order_items' });
OrderItem.belongsTo(Product, { foreignKey: 'product_id', as: 'product' });

module.exports = {
  sequelize,
  User,
  Category,
  Product,
  Cart,
  Order,
  OrderItem,
};
