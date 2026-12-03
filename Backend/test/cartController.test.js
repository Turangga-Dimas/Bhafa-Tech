const assert = require('node:assert/strict');
const { afterEach, test } = require('node:test');
const { Cart } = require('../src/models');
const cartController = require('../src/controllers/cartController');

const originalDestroy = Cart.destroy;

afterEach(() => {
  Cart.destroy = originalDestroy;
});

test('clears only the authenticated user cart', async () => {
  let where;
  Cart.destroy = async (options) => {
    where = options.where;
  };
  const res = {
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

  await cartController.clearCart(
    { user: { id: 42 } },
    res,
    (error) => {
      throw error;
    },
  );

  assert.deepEqual(where, { user_id: 42 });
  assert.equal(res.statusCode, 200);
  assert.equal(res.body.success, true);
});
