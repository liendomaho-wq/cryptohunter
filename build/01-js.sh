#!/usr/bin/env bash
set -euo pipefail

cat > package.json <<'X'
{
  "name": "cryptohunter",
  "version": "1.0.0",
  "private": true,
  "main": "index.js",
  "scripts": { "android": "react-native run-android", "start": "react-native start" },
  "dependencies": {
    "react": "18.2.0",
    "react-native": "0.74.5",
    "ethers": "6.13.2",
    "@noble/curves": "1.4.2",
    "@noble/hashes": "1.4.0",
    "@scure/base": "1.1.7",
    "buffer": "6.0.3",
    "react-native-get-random-values": "1.11.0"
  },
  "devDependencies": {
    "@babel/core": "7.24.9",
    "@react-native/babel-preset": "0.74.85",
    "@react-native/metro-config": "0.74.85"
  },
  "engines": { "node": ">=18" }
}
X

cat > app.json <<'X'
{ "name": "CryptoHunter", "displayName": "CryptoHunter" }
X

cat > babel.config.js <<'X'
module.exports = { presets: ['module:@react-native/babel-preset'] };
X

cat > metro.config.js <<'X'
const { getDefaultConfig, mergeConfig } = require('@react-native/metro-config');
module.exports = mergeConfig(getDefaultConfig(__dirname), {});
X

cat > index.js <<'X'
require('react-native-get-random-values');
if (typeof global.Buffer === 'undefined') { global.Buffer = require('buffer').Buffer; }
if (typeof global.process === 'undefined') {
  global.process = {
    env: { NODE_ENV: 'production' },
    version: '',
    nextTick: (fn, ...a) => setTimeout(() => fn(...a), 0),
  };
}
if (typeof global.TextEncoder === 'undefined') {
  const { Buffer: B } = require('buffer');
  global.TextEncoder = class { encode(s) { return new Uint8Array(B.from(String(s), 'utf8')); } };
  global.TextDecoder = class { decode(u) { return B.from(u).toString('utf8'); } };
}
const { AppRegistry } = require('react-native');
const App = require('./App').default;
const { name } = require('./app.json');
AppRegistry.registerComponent(name, () => App);
X

echo "  ok: 01-js"
