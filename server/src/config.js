const crypto = require('node:crypto');

const ENGINE_PROTOCOLS = Object.freeze({
  xray: new Set([
    'vless',
    'vmess',
    'trojan',
    'shadowsocks',
    'socks',
    'hysteria',
    'hysteria2',
    'xray-json',
  ]),
  wireguard: new Set(['wireguard']),
});

function encryptionKey(encoded = process.env.CONFIG_ENCRYPTION_KEY) {
  const key = Buffer.from(encoded || '', 'base64');
  if (key.length !== 32) {
    throw new Error('CONFIG_ENCRYPTION_KEY must be base64 for exactly 32 random bytes');
  }
  return key;
}

function encryptConfig(config, key = encryptionKey()) {
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
  const ciphertext = Buffer.concat([cipher.update(config, 'utf8'), cipher.final()]);
  return {
    config_ciphertext: ciphertext.toString('base64'),
    config_iv: iv.toString('base64'),
    config_tag: cipher.getAuthTag().toString('base64'),
  };
}

function decryptConfig(record, key = encryptionKey()) {
  const decipher = crypto.createDecipheriv(
    'aes-256-gcm',
    key,
    Buffer.from(record.config_iv, 'base64'),
  );
  decipher.setAuthTag(Buffer.from(record.config_tag, 'base64'));
  return Buffer.concat([
    decipher.update(Buffer.from(record.config_ciphertext, 'base64')),
    decipher.final(),
  ]).toString('utf8');
}

function validateProfile(input) {
  if (!input || typeof input !== 'object' || Array.isArray(input)) {
    throw new Error('Profile must be an object');
  }

  const name = typeof input.name === 'string' ? input.name.trim() : '';
  const countryCode = typeof input.countryCode === 'string'
    ? input.countryCode.trim().toUpperCase()
    : '';
  const engine = input.engine;
  const accessType = input.accessType === 'premium' ? 'premium' : 'free';
  const protocol = typeof input.protocol === 'string'
    ? input.protocol.trim().toLowerCase()
    : '';
  const config = typeof input.config === 'string' ? input.config.trim() : '';

  if (!name || name.length > 80) throw new Error('Name must be 1–80 characters');
  if (!/^[A-Z]{2}$/.test(countryCode)) throw new Error('Country code must be a two-letter ISO code');
  if (!Object.hasOwn(ENGINE_PROTOCOLS, engine)) throw new Error('Unsupported engine');
  if (!ENGINE_PROTOCOLS[engine].has(protocol)) throw new Error('Unsupported protocol for engine');
  if (!config || Buffer.byteLength(config, 'utf8') > 32768) {
    throw new Error('Config must be 1–32768 bytes');
  }

  if (engine === 'wireguard') {
    if (!/^\[Interface\]$/im.test(config) ||
        !/^\[Peer\]$/im.test(config) ||
        !/^PrivateKey\s*=\s*\S+/im.test(config) ||
        !/^PublicKey\s*=\s*\S+/im.test(config) ||
        !/^Endpoint\s*=\s*\S+/im.test(config) ||
        !/^AllowedIPs\s*=\s*\S+/im.test(config)) {
      throw new Error('WireGuard config must include Interface, Peer, keys, Endpoint and AllowedIPs');
    }
  } else if (protocol === 'xray-json') {
    let parsed;
    try {
      parsed = JSON.parse(config);
    } catch {
      throw new Error('Xray JSON config is invalid');
    }
    if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
      throw new Error('Xray JSON config must be an object');
    }
  } else {
    const scheme = config.match(/^([a-z0-9+.-]+):\/\//i)?.[1]?.toLowerCase();
    const expected = protocol === 'shadowsocks' ? 'ss' : protocol;
    const aliases = protocol === 'hysteria2' ? ['hy', 'hy2', 'hysteria'] : [];
    if (scheme !== expected && !aliases.includes(scheme)) {
      throw new Error(`Config must use the ${expected}:// share-link format`);
    }
  }

  return {
    name,
    countryCode,
    engine,
    protocol,
    accessType,
    config,
    enabled: input.enabled !== false,
  };
}

module.exports = {
  decryptConfig,
  encryptConfig,
  encryptionKey,
  validateProfile,
};
