const request = require('supertest');
const app = require('../src/app');
const sequelize = require('../src/config/db');

beforeAll(async () => {
  // use sqlite in-memory or ensure DB exists. For simplicity, just sync models
  await sequelize.sync({ force: true });
});

afterAll(async () => {
  await sequelize.close();
});

describe('Auth routes', () => {
  test('register and login', async () => {
    const payload = { name: 'Test', email: 'test@example.com', password: 'password123' };
    const res = await request(app).post('/api/auth/register').send(payload);
    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    const login = await request(app).post('/api/auth/login').send({ email: payload.email, password: payload.password });
    expect(login.statusCode).toBe(200);
    expect(login.body.success).toBe(true);
    expect(login.body.data.token).toBeTruthy();
  });
});
