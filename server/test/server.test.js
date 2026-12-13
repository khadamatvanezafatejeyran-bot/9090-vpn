const test = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { once } = require('node:events');
const { encryptConfig } = require('../src/config');
const { createApp } = require('../src/server');

const key = crypto.randomBytes(32);
const config = 'vless://test-profile@example.org:443#DE';
const encrypted = encryptConfig(config, key);
const baseRow = {
  id: '98b34047-f250-44e1-a665-c103d3ee6ab0',
  name: 'Germany',
  country_code: 'DE',
  engine: 'xray',
  protocol: 'vless',
  enabled: true,
  created_at: new Date('2026-01-01T00:00:00Z'),
  ...encrypted,
};

function createPool() {
  return {
    async query(sql) {
      if (sql.includes('WHERE id = $1 AND enabled = true')) {
        return { rows: [baseRow] };
      }
      if (sql.includes('FROM vpn_servers WHERE enabled = true')) {
        return { rows: [{ id: baseRow.id, name: baseRow.name, country_code: baseRow.country_code, engine: baseRow.engine, protocol: baseRow.protocol }] };
      }
      if (sql.includes('FROM vpn_servers ORDER BY created_at DESC')) {
        return { rows: [baseRow] };
      }
      throw new Error('Unexpected query');
    },
  };
}

async function listen(t, app) {
  const server = app.listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(() => new Promise((resolve) => server.close(resolve)));
  return `http://127.0.0.1:${server.address().port}`;
}

function app() {
  return createApp({
    pool: createPool(),
    adminUsername: 'test-admin',
    adminPassword: 'a-long-test-password',
    sessionSecret: 'a-test-secret-that-is-long-enough',
    configKey: key,
  });
}

test('public server metadata does not include VPN profile material', async (t) => {
  const origin = await listen(t, app());
  const response = await fetch(`${origin}/api/v1/servers`);
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.equal(body.length, 1);
  assert.equal(body[0].engine, 'xray');
  assert.equal(Object.hasOwn(body[0], 'config'), false);
});

test('profile is delivered only on the just-in-time endpoint with no-store', async (t) => {
  const origin = await listen(t, app());
  const response = await fetch(`${origin}/api/v1/servers/${baseRow.id}/profile`);
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('cache-control'), 'no-store');
  assert.equal((await response.json()).config, config);
});

test('admin profile list requires a valid login token', async (t) => {
  const origin = await listen(t, app());
  const unauthorized = await fetch(`${origin}/api/admin/servers`);
  assert.equal(unauthorized.status, 401);

  const login = await fetch(`${origin}/api/admin/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ username: 'test-admin', password: 'a-long-test-password' }),
  });
  assert.equal(login.status, 200);
  const { token } = await login.json();
  const response = await fetch(`${origin}/api/admin/servers`, {
    headers: { authorization: `Bearer ${token}` },
  });
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('cache-control'), 'no-store');
  assert.equal((await response.json())[0].config, config);
});
