const assert = require('node:assert/strict');
const { afterEach, test } = require('node:test');
const { Product } = require('../src/models');
const productController = require('../src/controllers/productController');

const originalCreate = Product.create;
const originalFindAll = Product.findAll;

afterEach(() => {
  Product.create = originalCreate;
  Product.findAll = originalFindAll;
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

test('seller product uploads belong to the seller and appear in public catalog', async () => {
  let uploadedProduct;
  Product.create = async (values) => {
    uploadedProduct = { id: 27, ...values };
    return uploadedProduct;
  };

  const uploadResponse = createResponse();
  await productController.createProduct(
    {
      body: {
        category_id: '3',
        name: 'Keyboard',
        description: 'Mechanical keyboard',
        price: '250000',
        stock: '4',
      },
      file: { filename: 'keyboard.jpg' },
      user: { id: 18, role: 'umkm' },
    },
    uploadResponse,
    (error) => {
      throw error;
    }
  );

  assert.equal(uploadResponse.statusCode, 201);
  assert.equal(uploadedProduct.user_id, 18);
  assert.equal(uploadedProduct.image, 'keyboard.jpg');

  Product.findAll = async (options) => {
    assert.deepEqual(options.where, {});
    return [uploadedProduct];
  };
  const catalogResponse = createResponse();
  await productController.getAllProducts(
    { query: {} },
    catalogResponse,
    (error) => {
      throw error;
    }
  );

  assert.equal(catalogResponse.statusCode, 200);
  assert.equal(catalogResponse.body.count, 1);
  assert.equal(catalogResponse.body.data[0].name, 'Keyboard');
});
