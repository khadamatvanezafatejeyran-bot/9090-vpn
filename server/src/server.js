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
    countryCode: String(record.country_code || '').trim(),
    engine: record.engine,
    protocol: record.protocol,
    accessType: record.access_type || 'free',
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
  app.set('trust proxy', 1);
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
         FROM vpn_servers WHERE enabled = true AND COALESCE(access_type, 'free') = 'free'
           AND EXISTS (SELECT 1 FROM countries
                       WHERE countries.country_code = vpn_servers.country_code AND countries.enabled = true)
         ORDER BY country_code, name`,
      );
      res.json(rows.map((row) => ({
        id: row.id,
        name: row.name,
        countryCode: String(row.country_code || '').trim(),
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
        `SELECT id, name, country_code, engine, protocol, access_type, config_ciphertext, config_iv, config_tag
         FROM vpn_servers WHERE id = $1 AND enabled = true AND COALESCE(access_type, 'free') = 'free'
           AND EXISTS (SELECT 1 FROM countries
                       WHERE countries.country_code = vpn_servers.country_code AND countries.enabled = true)`,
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
        `SELECT id, name, country_code, engine, protocol, access_type, enabled, created_at,
                config_ciphertext, config_iv, config_tag
         FROM vpn_servers ORDER BY created_at DESC`,
      );
      res.set('Cache-Control', 'no-store');
      res.json(rows.map((row) => safeProfile(row, true, configKey)));
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/admin/countries', requireAdmin, async (_req, res, next) => {
    try {
      const { rows } = await pool.query(
        `SELECT c.country_code, c.name, c.enabled, COUNT(s.id)::int AS server_count
         FROM countries c LEFT JOIN vpn_servers s ON s.country_code = c.country_code
         GROUP BY c.country_code, c.name, c.enabled ORDER BY c.name`,
      );
      res.set('Cache-Control', 'no-store');
      res.json(rows.map((row) => ({
        countryCode: row.country_code.trim(), name: row.name,
        enabled: row.enabled, serverCount: row.server_count,
      })));
    } catch (error) { next(error); }
  });

  app.post('/api/admin/countries', requireAdmin, async (req, res, next) => {
    try {
      const countryCode = typeof req.body?.countryCode === 'string' ? req.body.countryCode.trim().toUpperCase() : '';
      const name = typeof req.body?.name === 'string' ? req.body.name.trim() : '';
      if (!/^[A-Z]{2}$/.test(countryCode) || !name || name.length > 80) {
        return res.status(400).json({ error: 'کد کشور باید دو حرف انگلیسی و نام کشور ۱ تا ۸۰ نویسه باشد.' });
      }
      const { rows } = await pool.query(
        'INSERT INTO countries (country_code, name, enabled) VALUES ($1, $2, $3) RETURNING country_code, name, enabled',
        [countryCode, name, req.body.enabled !== false],
      );
      res.status(201).json({ countryCode: rows[0].country_code.trim(), name: rows[0].name, enabled: rows[0].enabled });
    } catch (error) {
      if (error.code === '23505') return res.status(409).json({ error: 'این کد کشور قبلاً ثبت شده است.' });
      next(error);
    }
  });

  app.put('/api/admin/countries/:code', requireAdmin, async (req, res, next) => {
    try {
      const code = String(req.params.code || '').toUpperCase();
      const name = typeof req.body?.name === 'string' ? req.body.name.trim() : '';
      if (!/^[A-Z]{2}$/.test(code) || !name || name.length > 80) {
        return res.status(400).json({ error: 'نام کشور باید بین ۱ تا ۸۰ نویسه باشد.' });
      }
      const { rows } = await pool.query(
        'UPDATE countries SET name = $1, enabled = $2, updated_at = NOW() WHERE country_code = $3 RETURNING country_code, name, enabled',
        [name, req.body.enabled !== false, code],
      );
      if (!rows[0]) return res.status(404).json({ error: 'کشور پیدا نشد.' });
      res.json({ countryCode: rows[0].country_code.trim(), name: rows[0].name, enabled: rows[0].enabled });
    } catch (error) { next(error); }
  });

  app.delete('/api/admin/countries/:code', requireAdmin, async (req, res, next) => {
    try {
      const code = String(req.params.code || '').toUpperCase();
      const count = await pool.query('SELECT COUNT(*)::int AS total FROM vpn_servers WHERE country_code = $1', [code]);
      if (count.rows[0].total > 0) return res.status(409).json({ error: 'این کشور سرور دارد؛ ابتدا سرورهای آن را منتقل یا حذف کنید.' });
      const result = await pool.query('DELETE FROM countries WHERE country_code = $1', [code]);
      if (result.rowCount === 0) return res.status(404).json({ error: 'کشور پیدا نشد.' });
      res.status(204).end();
    } catch (error) { next(error); }
  });

  app.get('/api/admin/announcements', requireAdmin, async (_req, res, next) => {
    try {
      const { rows } = await pool.query('SELECT id, message, enabled, created_at FROM announcements ORDER BY created_at DESC');
      res.set('Cache-Control', 'no-store');
      res.json(rows);
    } catch (error) { next(error); }
  });

  app.post('/api/admin/announcements', requireAdmin, async (req, res, next) => {
    try {
      const message = typeof req.body?.message === 'string' ? req.body.message.trim() : '';
      if (!message || message.length > 300) return res.status(400).json({error:'متن پیام باید بین ۱ تا ۳۰۰ نویسه باشد.'});
      const { rows } = await pool.query('INSERT INTO announcements (message, enabled) VALUES ($1, $2) RETURNING id, message, enabled, created_at', [message, req.body.enabled !== false]);
      res.status(201).json(rows[0]);
    } catch (error) { next(error); }
  });

  app.put('/api/admin/announcements/:id', requireAdmin, async (req, res, next) => {
    try {
      const message = typeof req.body?.message === 'string' ? req.body.message.trim() : '';
      if (!message || message.length > 300) return res.status(400).json({error:'متن پیام باید بین ۱ تا ۳۰۰ نویسه باشد.'});
      const { rows } = await pool.query('UPDATE announcements SET message=$1, enabled=$2, updated_at=NOW() WHERE id=$3 RETURNING id, message, enabled, created_at', [message, req.body.enabled !== false, req.params.id]);
      if (!rows[0]) return res.status(404).json({error:'پیام پیدا نشد.'});
      res.json(rows[0]);
    } catch (error) { next(error); }
  });

  app.delete('/api/admin/announcements/:id', requireAdmin, async (req, res, next) => {
    try {
      const result = await pool.query('DELETE FROM announcements WHERE id=$1', [req.params.id]);
      if (!result.rowCount) return res.status(404).json({error:'پیام پیدا نشد.'});
      res.status(204).end();
    } catch (error) { next(error); }
  });

  app.get('/api/admin/banners', requireAdmin, async (_req, res, next) => {
    try {
      const { rows } = await pool.query('SELECT id, title, image_url, target_url, enabled, created_at FROM banners ORDER BY created_at DESC');
      res.set('Cache-Control', 'no-store');
      res.json(rows.map(row => ({id:row.id,title:row.title,imageUrl:row.image_url,targetUrl:row.target_url,enabled:row.enabled,createdAt:row.created_at})));
    } catch (error) { next(error); }
  });

  app.post('/api/admin/banners', requireAdmin, async (req, res, next) => {
    try {
      const title = typeof req.body?.title === 'string' ? req.body.title.trim() : '';
      const imageUrl = typeof req.body?.imageUrl === 'string' ? req.body.imageUrl.trim() : '';
      const targetUrl = typeof req.body?.targetUrl === 'string' ? req.body.targetUrl.trim() : '';
      if (!title || title.length > 120 || !/^https:\/\//i.test(imageUrl) || imageUrl.length > 1000 || (targetUrl && (!/^https:\/\//i.test(targetUrl) || targetUrl.length > 1000))) {
        return res.status(400).json({error:'عنوان الزامی است و نشانی تصویر و لینک مقصد باید HTTPS معتبر باشند.'});
      }
      const { rows } = await pool.query('INSERT INTO banners (title,image_url,target_url,enabled) VALUES ($1,$2,$3,$4) RETURNING id,title,image_url,target_url,enabled,created_at', [title,imageUrl,targetUrl || null,req.body.enabled !== false]);
      res.status(201).json({id:rows[0].id,title:rows[0].title,imageUrl:rows[0].image_url,targetUrl:rows[0].target_url,enabled:rows[0].enabled,createdAt:rows[0].created_at});
    } catch (error) { next(error); }
  });

  app.put('/api/admin/banners/:id', requireAdmin, async (req, res, next) => {
    try {
      const title = typeof req.body?.title === 'string' ? req.body.title.trim() : '';
      const imageUrl = typeof req.body?.imageUrl === 'string' ? req.body.imageUrl.trim() : '';
      const targetUrl = typeof req.body?.targetUrl === 'string' ? req.body.targetUrl.trim() : '';
      if (!title || title.length > 120 || !/^https:\/\//i.test(imageUrl) || imageUrl.length > 1000 || (targetUrl && (!/^https:\/\//i.test(targetUrl) || targetUrl.length > 1000))) {
        return res.status(400).json({error:'عنوان الزامی است و نشانی تصویر و لینک مقصد باید HTTPS معتبر باشند.'});
      }
      const { rows } = await pool.query('UPDATE banners SET title=$1,image_url=$2,target_url=$3,enabled=$4,updated_at=NOW() WHERE id=$5 RETURNING id,title,image_url,target_url,enabled,created_at', [title,imageUrl,targetUrl || null,req.body.enabled !== false,req.params.id]);
      if (!rows[0]) return res.status(404).json({error:'بنر پیدا نشد.'});
      res.json({id:rows[0].id,title:rows[0].title,imageUrl:rows[0].image_url,targetUrl:rows[0].target_url,enabled:rows[0].enabled,createdAt:rows[0].created_at});
    } catch (error) { next(error); }
  });

  app.delete('/api/admin/banners/:id', requireAdmin, async (req, res, next) => {
    try {
      const result = await pool.query('DELETE FROM banners WHERE id=$1', [req.params.id]);
      if (!result.rowCount) return res.status(404).json({error:'بنر پیدا نشد.'});
      res.status(204).end();
    } catch (error) { next(error); }
  });

  app.get('/api/admin/video-ads', requireAdmin, async (_req, res, next) => {
    try {
      const { rows } = await pool.query(
        'SELECT slot_key, ad_unit_id, enabled FROM video_ad_settings ORDER BY slot_key',
      );
      res.set('Cache-Control', 'no-store');
      res.json(rows.map((row) => ({ slot: row.slot_key, adUnitId: row.ad_unit_id, enabled: row.enabled })));
    } catch (error) { next(error); }
  });

  app.put('/api/admin/video-ads', requireAdmin, async (req, res, next) => {
    try {
      const slots = [
        { key: 'before_connect', adUnitId: req.body?.beforeUnitId, enabled: req.body?.beforeEnabled === true },
        { key: 'after_connect', adUnitId: req.body?.afterUnitId, enabled: req.body?.afterEnabled === true },
      ];
      for (const slot of slots) {
        const adUnitId = typeof slot.adUnitId === 'string' ? slot.adUnitId.trim() : '';
        if (adUnitId.length > 300) return res.status(400).json({ error: 'شناسهٔ تبلیغ حداکثر ۳۰۰ نویسه است.' });
        await pool.query(
          `INSERT INTO video_ad_settings (slot_key, ad_unit_id, enabled)
           VALUES ($1, $2, $3)
           ON CONFLICT (slot_key) DO UPDATE
           SET ad_unit_id = EXCLUDED.ad_unit_id, enabled = EXCLUDED.enabled, updated_at = NOW()`,
          [slot.key, adUnitId || null, slot.enabled && Boolean(adUnitId)],
        );
      }
      res.json({ ok: true });
    } catch (error) { next(error); }
  });

  app.get('/api/v1/ads', async (_req, res, next) => {
    try {
      const { rows } = await pool.query(
        'SELECT slot_key, ad_unit_id, enabled FROM video_ad_settings ORDER BY slot_key',
      );
      res.set('Cache-Control', 'public, max-age=60');
      res.json(rows.map((row) => ({ slot: row.slot_key, adUnitId: row.ad_unit_id, enabled: row.enabled })));
    } catch (error) { next(error); }
  });

  app.get('/api/v1/content', async (_req, res, next) => {
    try {
      const [announcementResult, bannerResult] = await Promise.all([
        pool.query('SELECT id, message FROM announcements WHERE enabled=true ORDER BY created_at DESC'),
        pool.query('SELECT id, title, image_url, target_url FROM banners WHERE enabled=true ORDER BY created_at DESC LIMIT 1'),
      ]);
      res.set('Cache-Control', 'public, max-age=60');
      res.json({
        announcements: announcementResult.rows,
        banner: bannerResult.rows[0] ? {id:bannerResult.rows[0].id,title:bannerResult.rows[0].title,imageUrl:bannerResult.rows[0].image_url,targetUrl:bannerResult.rows[0].target_url} : null,
      });
    } catch (error) { next(error); }
  });

  app.post('/api/admin/servers', requireAdmin, async (req, res, next) => {
    try {
      const profile = validateProfile(req.body);
      const encrypted = encryptConfig(profile.config, configKey);
      const { rows } = await pool.query(
        `INSERT INTO vpn_servers
          (name, country_code, engine, protocol, access_type, enabled, config_ciphertext, config_iv, config_tag)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
         RETURNING id, name, country_code, engine, protocol, access_type, enabled, created_at,
                   config_ciphertext, config_iv, config_tag`,
        [profile.name, profile.countryCode, profile.engine, profile.protocol, profile.accessType, profile.enabled,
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
         SET name = $1, country_code = $2, engine = $3, protocol = $4, access_type = $5, enabled = $6,
             config_ciphertext = $7, config_iv = $8, config_tag = $9, updated_at = NOW()
         WHERE id = $10
         RETURNING id, name, country_code, engine, protocol, access_type, enabled, created_at,
                   config_ciphertext, config_iv, config_tag`,
        [profile.name, profile.countryCode, profile.engine, profile.protocol, profile.accessType, profile.enabled,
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
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      access_type VARCHAR(16) NOT NULL DEFAULT 'free' CHECK (access_type IN ('free', 'premium'))
    )
  `);
  await pool.query("ALTER TABLE vpn_servers ADD COLUMN IF NOT EXISTS access_type VARCHAR(16) NOT NULL DEFAULT 'free'");
  await pool.query(`
    CREATE TABLE IF NOT EXISTS countries (
      country_code CHAR(2) PRIMARY KEY,
      name VARCHAR(80) NOT NULL,
      enabled BOOLEAN NOT NULL DEFAULT TRUE,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query(`
    INSERT INTO countries (country_code, name)
    SELECT DISTINCT country_code, country_code FROM vpn_servers
    ON CONFLICT (country_code) DO NOTHING
  `);
  await pool.query(`
    INSERT INTO countries (country_code, name) VALUES
      ('DE', 'آلمان'), ('NL', 'هلند'), ('US', 'ایالات متحده'), ('GB', 'بریتانیا'),
      ('FR', 'فرانسه'), ('TR', 'ترکیه'), ('AE', 'امارات'), ('CA', 'کانادا'),
      ('JP', 'ژاپن'), ('SG', 'سنگاپور'), ('SE', 'سوئد'), ('IT', 'ایتالیا'),
      ('ES', 'اسپانیا'), ('FI', 'فنلاند'), ('PL', 'لهستان')
    ON CONFLICT (country_code) DO NOTHING
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS announcements (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      message VARCHAR(300) NOT NULL,
      enabled BOOLEAN NOT NULL DEFAULT TRUE,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS banners (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      title VARCHAR(120) NOT NULL,
      image_url TEXT NOT NULL,
      target_url TEXT,
      enabled BOOLEAN NOT NULL DEFAULT TRUE,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS vpn_servers_archive_before_panel_rebuild
      (LIKE vpn_servers INCLUDING ALL)
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS panel_migrations (
      migration_key VARCHAR(120) PRIMARY KEY,
      applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query(`
    DO $migration$
    BEGIN
      IF NOT EXISTS (
        SELECT 1 FROM panel_migrations
        WHERE migration_key = 'reset_old_server_configs_2026_12_30'
      ) THEN
        INSERT INTO vpn_servers_archive_before_panel_rebuild
        SELECT * FROM vpn_servers
        ON CONFLICT (id) DO NOTHING;
        DELETE FROM vpn_servers;
        DELETE FROM countries
        WHERE country_code NOT IN ('DE','NL','US','GB','FR','TR','AE','CA','JP','SG','SE','IT','ES','FI','PL');
        INSERT INTO panel_migrations (migration_key)
        VALUES ('reset_old_server_configs_2026_12_30');
      END IF;
    END;
    $migration$;
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS video_ad_settings (
      slot_key VARCHAR(32) PRIMARY KEY CHECK (slot_key IN ('before_connect', 'after_connect')),
      ad_unit_id VARCHAR(300),
      enabled BOOLEAN NOT NULL DEFAULT FALSE,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  await pool.query(`
    INSERT INTO video_ad_settings (slot_key, enabled)
    VALUES ('before_connect', FALSE), ('after_connect', FALSE)
    ON CONFLICT (slot_key) DO NOTHING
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
