// This test will not call real blockchain. It's a placeholder for your token endpoints.
const request = require('supertest');
const app = require('../src/app');
const sequelize = require('../src/config/db');

let token;

beforeAll(async () => {
  await sequelize.sync({ force: true });
  await request(app).post('/api/auth/register').send({ name: 'User', email: 'user@example.com', password: 'pass' });
  const res = await request(app).post('/api/auth/login').send({ email: 'user@example.com', password: 'pass' });
  token = res.body.data.token;
});

afterAll(async () => {
  await sequelize.close();
});

describe('Token routes', () => {
  test('mint should fail without contract configured', async () => {
    const res = await request(app).post('/api/tokens/mint')
      .set('Authorization', `Bearer ${token}`)
      .send({ assetId: 1, toAddress: '0xabc', amount: '1000', signerPrivateKey: '' });
    // because blockchain service will throw (no contract or missing key)
    expect(res.statusCode).toBeGreaterThanOrEqual(400);
  });
});
