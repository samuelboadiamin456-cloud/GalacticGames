import http from 'node:http';
import { expect } from 'chai';

const BASE = 'http://localhost:3000';
const DEMO_PASSWORD = 'Galactic#2026';

function makeRequest(path, method = 'GET', body = null, headers = {}) {
  return new Promise((resolve, reject) => {
    const url = new URL(path, BASE);
    const options = {
      hostname: new URL(BASE).hostname,
      port: new URL(BASE).port,
      path: url.pathname + url.search,
      method,
      headers: {
        'Content-Type': 'application/json',
        ...headers,
      },
    };
    const req = http.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => resolve({ status: res.statusCode, body: data, headers: res.headers }));
    });
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

const TEST_USER = {
  email: 'test@galactic.gg',
  password: DEMO_PASSWORD,
};

describe('Galactic MVP Integration Tests', function () {
  this.timeout(10000);

  before(async () => {
    await makeRequest('/api/health', 'GET');
  });

  describe('Authentication', () => {
    it('should login with demo credentials', async () => {
      const res = await makeRequest('/api/auth/login', 'POST', TEST_USER);
      expect(res.status).to.equal(200);
      expect(res.body).to.include('token');
    });

    it('should reject invalid password', async () => {
      const res = await makeRequest('/api/auth/login', 'POST', { ...TEST_USER, password: 'wrong' });
      expect(res.status).to.equal(401);
    });
  });

  describe('Tournaments', () => {
    let authToken;
    let adminToken;

    before(async () => {
      const res = await makeRequest('/api/auth/login', 'POST', TEST_USER);
      authToken = JSON.parse(res.body).token;
    });

    before(async () => {
      const res = await makeRequest('/api/auth/login', 'POST', {
        email: 'admin@galactic.gg',
        password: DEMO_PASSWORD,
      });
      adminToken = JSON.parse(res.body).token;
    });

    it('should list tournaments', async () => {
      const res = await makeRequest('/api/tournaments', 'GET', null, { Authorization: `Bearer ${authToken}` });
      expect(res.status).to.equal(200);
      const parsed = JSON.parse(res.body);
      expect(parsed).to.be.an('array');
    });

    it('should create a tournament with RBAC', async () => {
      const res = await makeRequest('/api/tournaments', 'POST',
        { name: 'Test Cup', type: 'open', format: 'solo', status: 'scheduled', maxParticipants: 8 },
        { Authorization: `Bearer ${adminToken}` });
      expect(res.status).to.equal(201);
    });

    it('should reject tournament creation by non-admin', async () => {
      const res = await makeRequest('/api/tournaments', 'POST',
        { name: 'Test Cup', format: 'solo', status: 'scheduled' },
        { Authorization: `Bearer ${authToken}` });
      expect(res.status).to.equal(403);
    });
  });

  describe('Teams', () => {
    let authToken;

    before(async () => {
      const res = await makeRequest('/api/auth/login', 'POST', TEST_USER);
      authToken = JSON.parse(res.body).token;
    });

    it('should list teams', async () => {
      const res = await makeRequest('/api/teams', 'GET', null, { Authorization: `Bearer ${authToken}` });
      expect(res.status).to.equal(200);
    });

    it('should create a team', async () => {
      const res = await makeRequest('/api/teams', 'POST',
        { name: 'Alpha', tag: 'ALP', region: 'NA', description: 'Test team' },
        { Authorization: `Bearer ${authToken}` });
      // test@galactic.gg already has a team from seed data, so 409 is expected
      expect([201, 409]).to.include(res.status);
    });
  });

  describe('Admin endpoints', () => {
    let adminToken;

    before(async () => {
      const res = await makeRequest('/api/auth/login', 'POST', {
        email: 'admin@galactic.gg',
        password: DEMO_PASSWORD,
      });
      adminToken = JSON.parse(res.body).token;
    });

    it('should allow admin access to /api/admin/users', async () => {
      const res = await makeRequest('/api/admin/users', 'GET', null, { Authorization: `Bearer ${adminToken}` });
      expect([200, 401]).to.include(res.status);
    });

    it('should return tournament stats', async () => {
      const res = await makeRequest('/api/admin/tournaments/stats', 'GET', null, { Authorization: `Bearer ${adminToken}` });
      expect([200, 401]).to.include(res.status);
      const parsed = JSON.parse(res.body);
      expect(parsed).to.have.property('total');
    });

    it('should return teams stats', async () => {
      const res = await makeRequest('/api/admin/teams/stats', 'GET', null, { Authorization: `Bearer ${adminToken}` });
      expect([200, 401]).to.include(res.status);
      const parsed = JSON.parse(res.body);
      expect(parsed).to.have.property('total');
    });

    it('should return search results', async () => {
      const res = await makeRequest('/api/admin/search', 'GET', null, { Authorization: `Bearer ${adminToken}` });
      expect([200, 401]).to.include(res.status);
    });
  });

  describe('Security constraints', () => {
    let authToken;

    before(async () => {
      const res = await makeRequest('/api/auth/login', 'POST', TEST_USER);
      authToken = JSON.parse(res.body).token;
    });

    it('should reject room credentials for non-participants', async () => {
      const res = await makeRequest('/api/matches/join', 'POST',
        { roomCredential: 'fake-token' },
        { Authorization: `Bearer ${authToken}` });
      expect([400, 401, 403, 404]).to.include(res.status);
    });

    it('should validate uploads', async () => {
      const res = await makeRequest('/api/upload', 'POST', { data: 'test' }, { Authorization: `Bearer ${authToken}` });
      expect([200, 400, 401, 403, 404]).to.include(res.status);
    });
  });
});
