const assert = require('node:assert/strict');
const { afterEach, test } = require('node:test');
const { sequelize, Order, OrderItem, Cart } = require('../src/models');
const orderController = require('../src/controllers/orderController');

const originalTransaction = sequelize.transaction;
const originalCartFindAll = Cart.findAll;
const originalCartDestroy = Cart.destroy;
const originalItemFindByPk = OrderItem.findByPk;
const originalItemFindAll = OrderItem.findAll;
const originalItemCreate = OrderItem.create;
const originalOrderFindByPk = Order.findByPk;
const originalOrderCreate = Order.create;

afterEach(() => {
  sequelize.transaction = originalTransaction;
  Cart.findAll = originalCartFindAll;
  Cart.destroy = originalCartDestroy;
  OrderItem.findByPk = originalItemFindByPk;
  OrderItem.findAll = originalItemFindAll;
  OrderItem.create = originalItemCreate;
  Order.findByPk = originalOrderFindByPk;
  Order.create = originalOrderCreate;
});

function createResponse() {
  return {
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(body) {
      this.body = body;
      return this;
    },
  };
}

test('seller can advance status for their own order item', async () => {
  const transaction = {
    LOCK: { UPDATE: 'UPDATE' },
    commit: async () => {},
    rollback: async () => {},
  };
  sequelize.transaction = async () => transaction;

  const item = {
    id: 21,
    order_id: 7,
    quantity: 2,
    seller_status: 'pending',
    product: { user_id: 4, increment: async () => {} },
    update: async function (values) {
      Object.assign(this, values);
    },
  };
  OrderItem.findByPk = async () => item;
  OrderItem.findAll = async () => [{ seller_status: item.seller_status }];
  const order = {
    update: async function (values) {
      Object.assign(this, values);
    },
  };
  Order.findByPk = async () => order;

  const res = createResponse();
  await orderController.updateSellerItemStatus(
    {
      params: { itemId: '21' },
      body: { status: 'processing' },
      user: { id: 4, role: 'umkm' },
    },
    res,
    (error) => {
      throw error;
    }
  );

  assert.equal(res.statusCode, 200);
  assert.equal(item.seller_status, 'processing');
  assert.equal(order.status, 'processing');
});

test('seller cannot update another seller item', async () => {
  let rolledBack = false;
  sequelize.transaction = async () => ({
    LOCK: { UPDATE: 'UPDATE' },
    commit: async () => {},
    rollback: async () => {
      rolledBack = true;
    },
  });
  OrderItem.findByPk = async () => ({
    product: { user_id: 99 },
  });

  const res = createResponse();
  await orderController.updateSellerItemStatus(
    {
      params: { itemId: '21' },
      body: { status: 'processing' },
      user: { id: 4, role: 'umkm' },
    },
    res,
    (error) => {
      throw error;
    }
  );

  assert.equal(res.statusCode, 403);
  assert.equal(rolledBack, true);
});

test('checkout saves the selected payment method to the order', async () => {
  const transaction = {
    commit: async () => {},
    rollback: async () => {},
  };
  sequelize.transaction = async () => transaction;
  Cart.findAll = async () => [{
    product_id: 15,
    quantity: 2,
    product: {
      name: 'SSD',
      price: '100000',
      stock: 5,
      seller: { is_store_open: true },
      decrement: async () => {},
    },
  }];
  Cart.destroy = async () => {};
  OrderItem.create = async () => {};
  let createdOrder;
  Order.create = async (values) => {
    createdOrder = { id: 33, ...values };
    return createdOrder;
  };

  const res = createResponse();
  await orderController.checkout(
    {
      body: {
        shipping_address: 'Jl. Contoh 1',
        payment_method: 'QRIS',
        shipping_cost: 15000,
      },
      user: { id: 9, role: 'customer' },
    },
    res,
    (error) => {
      throw error;
    }
  );

  assert.equal(res.statusCode, 201);
  assert.equal(createdOrder.payment_method, 'QRIS');
  assert.equal(res.body.data.payment_method, 'QRIS');
});

test('checkout rejects a closed seller store', async () => {
  let rolledBack = false;
  sequelize.transaction = async () => ({
    commit: async () => {},
    rollback: async () => {
      rolledBack = true;
    },
  });
  Cart.findAll = async () => [{
    product_id: 15,
    quantity: 1,
    product: {
      name: 'SSD',
      stock: 5,
      seller: { is_store_open: false },
    },
  }];

  const res = createResponse();
  await orderController.checkout(
    {
      body: { shipping_address: 'Jl. Contoh 1', payment_method: 'COD' },
      user: { id: 9, role: 'customer' },
    },
    res,
    (error) => {
      throw error;
    }
  );

  assert.equal(res.statusCode, 400);
  assert.equal(rolledBack, true);
});
