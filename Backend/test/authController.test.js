const assert = require('node:assert/strict');
const { afterEach, test } = require('node:test');
const { User } = require('../src/models');
const authController = require('../src/controllers/authController');

const originalFindOne = User.findOne;
const originalCreate = User.create;
const originalFindByPk = User.findByPk;

afterEach(() => {
  User.findOne = originalFindOne;
  User.create = originalCreate;
  User.findByPk = originalFindByPk;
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

async function register(body, res = createResponse()) {
  await authController.register({ body }, res, (error) => {
    throw error;
  });
  return res;
}

test('registers a seller with store details', async () => {
  let createdUser;
  User.findOne = async () => null;
  User.create = async (values) => {
    createdUser = { id: 12, ...values };
    return createdUser;
  };

  const res = await register({
    name: 'Seller',
    email: 'seller@example.com',
    password: 'password123',
    role: 'umkm',
    store_name: 'Toko Seller',
    store_description: 'Komponen komputer',
  });

  assert.equal(res.statusCode, 201);
  assert.equal(res.body.data.role, 'umkm');
  assert.equal(res.body.data.store_name, 'Toko Seller');
  assert.equal(createdUser.store_description, 'Komponen komputer');
  assert.notEqual(createdUser.password, 'password123');
});

test('rejects public admin registration', async () => {
  User.findOne = async () => {
    assert.fail('User lookup should not run for a rejected role');
  };

  const res = await register({
    name: 'Admin',
    email: 'admin@example.com',
    password: 'password123',
    role: 'admin',
  });

  assert.equal(res.statusCode, 400);
  assert.match(res.body.message, /Jenis akun tidak valid/);
});

test('requires a store name for seller registration', async () => {
  User.findOne = async () => {
    assert.fail('User lookup should not run without a store name');
  };

  const res = await register({
    name: 'Seller',
    email: 'seller@example.com',
    password: 'password123',
    role: 'umkm',
  });

  assert.equal(res.statusCode, 400);
  assert.match(res.body.message, /Nama toko wajib diisi/);
});

test('defaults to customer and ignores public store fields', async () => {
  let createdUser;
  User.findOne = async () => null;
  User.create = async (values) => {
    createdUser = { id: 13, ...values };
    return createdUser;
  };

  const res = await register({
    name: 'Customer',
    email: 'customer@example.com',
    password: 'password123',
    store_name: 'Should not be saved',
  });

  assert.equal(res.statusCode, 201);
  assert.equal(createdUser.role, 'customer');
  assert.equal(createdUser.store_name, null);
});

test('updates the seller store open status', async () => {
  const user = {
    is_store_open: true,
    update: async function (values) {
      Object.assign(this, values);
    },
  };
  User.findByPk = async () => user;

  const res = createResponse();
  await authController.setStoreStatus(
    { body: { is_store_open: false }, user: { id: 8, role: 'umkm' } },
    res,
    (error) => {
      throw error;
    }
  );

  assert.equal(res.statusCode, 200);
  assert.equal(user.is_store_open, false);
  assert.equal(res.body.data.is_store_open, false);
});

test('updates profile fields and allows clearing optional contact details', async () => {
  const user = {
    id: 21,
    name: 'Old name',
    email: 'user@example.com',
    phone: '08123456789',
    address: 'Old address',
    role: 'customer',
    update: async function (values) {
      Object.assign(this, values);
    },
  };
  User.findByPk = async () => user;
  const res = createResponse();

  await authController.updateProfile(
    {
      body: { name: 'New name', phone: '', address: '' },
      user: { id: user.id },
    },
    res,
    (error) => {
      throw error;
    },
  );

  assert.equal(res.statusCode, 200);
  assert.equal(user.name, 'New name');
  assert.equal(user.phone, null);
  assert.equal(user.address, null);
});

test('rejects a blank profile name', async () => {
  const user = {
    id: 22,
    name: 'Existing name',
    role: 'customer',
    update: async () => {
      assert.fail('A blank profile name must not be saved');
    },
  };
  User.findByPk = async () => user;
  const res = createResponse();

  await authController.updateProfile(
    { body: { name: '   ' }, user: { id: user.id } },
    res,
    (error) => {
      throw error;
    },
  );

  assert.equal(res.statusCode, 400);
  assert.match(res.body.message, /Nama wajib diisi/);
});
