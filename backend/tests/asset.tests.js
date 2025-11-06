const request = require('supertest');
const app = require('../src/app');
const sequelize = require('../src/config/db');

let token;

beforeAll(async () => {
  await sequelize.sync({ force: true });
  // create a user
  await request(app).post('/api/auth/register').send({ name: 'Owner', email: 'owner@example.com', password: 'pass' });
  const res = await request(app).post('/api/auth/login').send({ email: 'owner@example.com', password: 'pass' });
  token = res.body.data.token;
});

afterAll(async () => {
  await sequelize.close();
});

describe('Asset routes', () => {
  test('create asset', async () => {
    const res = await request(app).post('/api/assets')
      .set('Authorization', `Bearer ${token}`)
      .field('title', 'My Land')
      .field('description', 'Beautiful plot')
      .attach('document', Buffer.from('file'), 'doc.txt');
    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.title).toBe('My Land');
  });
});
