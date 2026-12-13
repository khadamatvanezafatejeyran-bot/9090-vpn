const crypto = require('node:crypto');
const path = require('node:path');
const express = require('express');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { Pool } = require('pg');
const { decryptConfig, encryptConfig, encryptionKey, validateProfile } = require('./config');

function requiredEnv(name, minLength = 1) {
  const value = process.env[name];
  if (!value || value.length < minLength) {
    throw new Error(`${name} must be set and at least ${minLength} characters`);
  }
  return value;
}

function sign(payload, secret) {
  return crypto.createHmac('sha256', secret).update(payload).digest('base64url');
}

function createToken(username, secret) {
  const payload = Buffer.from(JSON.stringify({
    sub: username,
    exp: Math.floor(Date.now() / 1000) + 60 * 30,
  })).toString('base64url');
  return `${payload}.${sign(payload, secret)}`;
}

function validToken(token, username, secret) {
  if (typeof token !== 'string') return false;
  const parts = token.split('.');
  if (parts.length !== 2) return false;
  const [payload, signature] = parts;
  const expected = Buffer.from(sign(payload, secret));
  const actual = Buffer.from(signature);
  if (expected.length !== actual.length || !crypto.timingSafeEqual(expected, actual)) return false;
  try {
    const claims = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    return claims.sub === username && Number.isInteger(claims.exp) && claims.exp > Date.now() / 1000;
  } catch {
    return false;
  }
}

function safeProfile(record, includeConfig = false, configKey) {
  const profile = {
    id: record.id,
    name: record.name,
    countryCode: record.country_code,
    engine: record.engine,
    protocol: record.protocol,
    enabled: record.enabled,
    createdAt: record.created_at,
  };
  if (includeConfig) {
    profile.config = decryptConfig(record, configKey);
  }
  return profile;
}

function createApp({ pool, adminUsername, adminPassword, sessionSecret, configKey }) {
  const app = express();
  app.disable('x-powered-by');
  app.use(helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        scriptSrc: ["'self'"],
        styleSrc: ["'self'"],
        imgSrc: ["'self'", 'data:'],
        connectSrc: ["'self'"],
        objectSrc: ["'none'"],
        baseUri: ["'self'"],
        frameAncestors: ["'none'"],
      },
    },
  }));
  app.use(express.json({ limit: '40kb', strict: true }));
  app.use(express.static(path.join(__dirname, '../public'), { index: false }));

  const publicLimit = rateLimit({ windowMs: 60_000, limit: 90, standardHeaders: 'draft-7', legacyHeaders: false });
  const loginLimit = rateLimit({ windowMs: 15 * 60_000, limit: 8, standardHeaders: 'draft-7', legacyHeaders: false });
  app.use('/api/v1', publicLimit);

  function requireAdmin(req, res, next) {
    const auth = req.get('authorization') || '';
    const token = auth.startsWith('Bearer ') ? auth.slice(7) : '';
    if (!validToken(token, adminUsername, sessionSecret)) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    return next();
  }

  app.get('/healthz', (_req, res) => res.status(200).json({ ok: true }));
  app.get('/admin', (_req, res) => res.sendFile(path.join(__dirname, '../public/admin.html')));

  app.get('/api/v1/servers', async (_req, res, next) => {
    try {
      const { rows } = await pool.query(
        `SELECT id, name, country_code, engine, protocol
         FROM vpn_servers WHERE enabled = true
         ORDER BY country_code, name`,
      );
      res.json(rows.map((row) => ({
        id: row.id,
        name: row.name,
        countryCode: row.country_code,
        engine: row.engine,
        protocol: row.protocol,
      })));
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/v1/servers/:id/profile', async (req, res, next) => {
    try {
      const { rows } = await pool.query(
        `SELECT id, name, country_code, engine, protocol, config_ciphertext, config_iv, config_tag
         FROM vpn_servers WHERE id = $1 AND enabled = true`,
        [req.params.id],
      );
      if (!rows[0]) return res.status(404).json({ error: 'Server not found' });
      res.set('Cache-Control', 'no-store');
      res.json({ ...safeProfile(rows[0]), config: decryptConfig(rows[0], configKey) });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/admin/login', loginLimit, (req, res) => {
    const username = typeof req.body?.username === 'string' ? req.body.username : '';
    const password = typeof req.body?.password === 'string' ? req.body.password : '';
    const expectedUser = Buffer.from(adminUsername);
    const actualUser = Buffer.from(username);
    const expectedPassword = Buffer.from(adminPassword);
    const actualPassword = Buffer.from(password);
    const userMatches = expectedUser.length === actualUser.length &&
      crypto.timingSafeEqual(expectedUser, actualUser);
    const passwordMatches = expectedPassword.length === actualPassword.length &&
      crypto.timingSafeEqual(expectedPassword, actualPassword);
    if (!userMatches || !passwordMatches) return res.status(401).json({ error: 'Invalid credentials' });
    res.set('Cache-Control', 'no-store');
    res.json({ token: createToken(adminUsername, sessionSecret) });
  });

  app.get('/api/admin/servers', requireAdmin, async (_req, res, next) => {
    try {
      const { rows } = await pool.query(
        `SELECT id, name, country_code, engine, protocol, enabled, created_at,
                config_ciphertext, config_iv, config_tag
         FROM vpn_servers ORDER BY created_at DESC`,
      );
      res.set('Cache-Control', 'no-store');
      res.json(rows.map((row) => safeProfile(row, true, configKey)));
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/admin/servers', requireAdmin, async (req, res, next) => {
    try {
      const profile = validateProfile(req.body);
      const encrypted = encryptConfig(profile.config, configKey);
      const { rows } = await pool.query(
        `INSERT INTO vpn_servers
          (name, country_code, engine, protocol, enabled, config_ciphertext, config_iv, config_tag)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         RETURNING id, name, country_code, engine, protocol, enabled, created_at,
                   config_ciphertext, config_iv, config_tag`,
        [profile.name, profile.countryCode, profile.engine, profile.protocol, profile.enabled,
          encrypted.config_ciphertext, encrypted.config_iv, encrypted.config_tag],
      );
      res.set('Cache-Control', 'no-store');
      res.status(201).json(safeProfile(rows[0], true, configKey));
    } catch (error) {
      if (error instanceof Error && !error.code) return res.status(400).json({ error: error.message });
      next(error);
    }
  });

  app.put('/api/admin/servers/:id', requireAdmin, async (req, res, next) => {
    try {
      const profile = validateProfile(req.body);
      const encrypted = encryptConfig(profile.config, configKey);
      const { rows } = await pool.query(
        `UPDATE vpn_servers
         SET name = $1, country_code = $2, engine = $3, protocol = $4, enabled = $5,
             config_ciphertext = $6, config_iv = $7, config_tag = $8, updated_at = NOW()
         WHERE id = $9
         RETURNING id, name, country_code, engine, protocol, enabled, created_at,
                   config_ciphertext, config_iv, config_tag`,
        [profile.name, profile.countryCode, profile.engine, profile.protocol, profile.enabled,
          encrypted.config_ciphertext, encrypted.config_iv, encrypted.config_tag, req.params.id],
      );
      if (!rows[0]) return res.status(404).json({ error: 'Server not found' });
      res.set('Cache-Control', 'no-store');
      res.json(safeProfile(rows[0], true, configKey));
    } catch (error) {
      if (error instanceof Error && !error.code) return res.status(400).json({ error: error.message });
      next(error);
    }
  });

  app.delete('/api/admin/servers/:id', requireAdmin, async (req, res, next) => {
    try {
      const result = await pool.query('DELETE FROM vpn_servers WHERE id = $1', [req.params.id]);
      if (result.rowCount === 0) return res.status(404).json({ error: 'Server not found' });
      res.status(204).end();
    } catch (error) {
      next(error);
    }
  });

  app.use((error, _req, res, _next) => {
    if (res.headersSent) return;
    console.error('Request failed:', error.message);
    res.status(500).json({ error: 'Internal server error' });
  });
  return app;
}

async function main() {
  const configKey = encryptionKey();
  const adminUsername = requiredEnv('ADMIN_USERNAME', 3);
  const adminPassword = requiredEnv('ADMIN_PASSWORD', 16);
  const sessionSecret = requiredEnv('SESSION_SECRET', 32);
  const databaseUrl = requiredEnv('DATABASE_URL');
  const pool = new Pool({ connectionString: databaseUrl, max: 10 });
  await pool.query(`
    CREATE TABLE IF NOT EXISTS vpn_servers (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      name VARCHAR(80) NOT NULL,
      country_code CHAR(2) NOT NULL,
      engine VARCHAR(16) NOT NULL CHECK (engine IN ('xray', 'wireguard')),
      protocol VARCHAR(24) NOT NULL,
      enabled BOOLEAN NOT NULL DEFAULT TRUE,
      config_ciphertext TEXT NOT NULL,
      config_iv TEXT NOT NULL,
      config_tag TEXT NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query('CREATE INDEX IF NOT EXISTS vpn_servers_enabled_country ON vpn_servers (enabled, country_code)');
  const app = createApp({ pool, adminUsername, adminPassword, sessionSecret, configKey });
  const port = Number(process.env.PORT || 8080);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT is invalid');
  app.listen(port, '0.0.0.0', () => console.log(`9090 VPN API listening on ${port}`));
}

if (require.main === module) {
  main().catch((error) => {
    console.error('Service startup failed:', error.message);
    process.exitCode = 1;
  });
}

module.exports = { createApp, createToken, validToken };
