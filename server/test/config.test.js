const test = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { decryptConfig, encryptConfig, validateProfile } = require('../src/config');

const key = crypto.randomBytes(32);

test('encrypts profile content and decrypts it without changing it', () => {
  const secret = '[Interface]\nPrivateKey = test-secret\n[Peer]\nPublicKey = public\nEndpoint = host:51820\nAllowedIPs = 0.0.0.0/0';
  const encrypted = encryptConfig(secret, key);
  assert.notEqual(encrypted.config_ciphertext, Buffer.from(secret).toString('base64'));
  assert.equal(decryptConfig(encrypted, key), secret);
});

test('authenticated encryption rejects modified ciphertext', () => {
  const encrypted = encryptConfig('profile', key);
  encrypted.config_ciphertext = Buffer.from('tampered').toString('base64');
  assert.throws(() => decryptConfig(encrypted, key));
});

test('validates WireGuard profiles without normalizing private configuration', () => {
  const config = '[Interface]\nPrivateKey = hidden\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = remote\nEndpoint = vpn.example:51820\nAllowedIPs = 0.0.0.0/0, ::/0';
  const profile = validateProfile({
    name: 'Primary',
    countryCode: 'de',
    engine: 'wireguard',
    protocol: 'wireguard',
    config,
  });
  assert.equal(profile.countryCode, 'DE');
  assert.equal(profile.config, config);
});

test('rejects malformed or mismatched protocol profiles', () => {
  assert.throws(() => validateProfile({
    name: 'Bad',
    countryCode: 'USA',
    engine: 'wireguard',
    protocol: 'wireguard',
    config: 'not a config',
  }));
  assert.throws(() => validateProfile({
    name: 'Bad',
    countryCode: 'US',
    engine: 'xray',
    protocol: 'vless',
    config: 'vmess://wrong-protocol',
  }));
});

test('validates Xray JSON profiles as JSON objects', () => {
  const profile = validateProfile({
    name: 'JSON profile',
    countryCode: 'US',
    engine: 'xray',
    protocol: 'xray-json',
    config: '{"outbounds":[]}',
  });
  assert.equal(profile.protocol, 'xray-json');
  assert.throws(() => validateProfile({
    name: 'Bad JSON',
    countryCode: 'US',
    engine: 'xray',
    protocol: 'xray-json',
    config: '[]',
  }));
});
