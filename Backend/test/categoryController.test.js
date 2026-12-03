const assert = require('node:assert/strict');
const { afterEach, test } = require('node:test');
const { Category } = require('../src/models');
const categoryController = require('../src/controllers/categoryController');

const originalFindOne = Category.findOne;
const originalCreate = Category.create;

afterEach(() => {
  Category.findOne = originalFindOne;
  Category.create = originalCreate;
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

test('creates a normalized category', async () => {
  Category.findOne = async () => null;
  Category.create = async (values) => ({ id: 7, ...values });
  const res = createResponse();

  await categoryController.createCategory(
    { body: { name: '  Komponen PC  ' } },
    res,
    (error) => {
      throw error;
    },
  );

  assert.equal(res.statusCode, 201);
  assert.equal(res.body.data.name, 'Komponen PC');
});

test('rejects duplicate category names', async () => {
  Category.findOne = async () => ({ id: 3, name: 'Komponen PC' });
  Category.create = async () => {
    assert.fail('A duplicate category must not be created');
  };
  const res = createResponse();

  await categoryController.createCategory(
    { body: { name: 'Komponen PC' } },
    res,
    (error) => {
      throw error;
    },
  );

  assert.equal(res.statusCode, 409);
  assert.match(res.body.message, /sudah digunakan/);
});
