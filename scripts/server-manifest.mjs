// Author: t.mccall
// Created Date: 2026-12-20
// Last Revision: 2026-12-20 by t.mccall
// Called by: release.yml

import { createHash, createPublicKey, verify } from 'node:crypto';
import { readFileSync } from 'node:fs';

const [file, signatureFile, version, url, notesFile] = process.argv.slice(2);
if (!file || !signatureFile || !version || !url) {
  console.error('Usage: node server-manifest.mjs <hum-server file> <signature file> <stored version> <download address> [notes file]');
  process.exit(2);
}

const stop = (message) => {
  console.error(message);
  process.exit(1);
};

const read = (path, encoding) => {
  try {
    return readFileSync(path, encoding);
  } catch {
    return stop(`Could not read ${path}.`);
  }
};

if (!/^\d+\.\d+\.\d+$/.test(version)) stop(`The version should look like 2026.4.1002, not "${version}".`);
if (!url.startsWith('https://')) stop(`The download address should start with https://, not "${url}".`);

const unwrap = (text, what) => {
  const lines = Buffer.from(text.replace(/\s+/g, ''), 'base64').toString('utf8').split('\n').map((line) => line.trimEnd()).filter(Boolean);
  if (lines.length === 0 || !lines[0].startsWith('untrusted comment:')) stop(`${what} is not in the form the Tauri signer writes.`);
  return lines;
};

const key = (process.env.HUM_UPDATER_PUBKEY ?? '').trim();
if (!key) stop('Set HUM_UPDATER_PUBKEY to the public update key first.');
const keyLines = unwrap(key, 'HUM_UPDATER_PUBKEY');
const keyBytes = Buffer.from(keyLines[1] ?? '', 'base64');
if (keyBytes.length !== 42 || keyBytes.subarray(0, 2).toString('latin1') !== 'Ed') stop('HUM_UPDATER_PUBKEY is not a public update key.');
const publicKey = createPublicKey({
  key: Buffer.concat([Buffer.from('302a300506032b6570032100', 'hex'), keyBytes.subarray(10)]),
  format: 'der',
  type: 'spki',
});

const signature = read(signatureFile, 'utf8').trim();
const lines = unwrap(signature, 'The signature');
const signed = Buffer.from(lines[1] ?? '', 'base64');
const prefix = 'trusted comment: ';
const comment = (lines[2] ?? '').startsWith(prefix) ? lines[2].slice(prefix.length) : null;
const global = Buffer.from(lines[3] ?? '', 'base64');
const kind = signed.subarray(0, 2).toString('latin1');
if (signed.length !== 74 || comment === null || global.length !== 64 || (kind !== 'ED' && kind !== 'Ed')) {
  stop('The signature is not in the form the Tauri signer writes.');
}
if (!signed.subarray(2, 10).equals(keyBytes.subarray(2, 10))) {
  stop('The signature was made with a different key than HUM_UPDATER_PUBKEY. Check that TAURI_SIGNING_PRIVATE_KEY and HUM_UPDATER_PUBKEY are a pair.');
}

const bytes = read(file);
const message = kind === 'ED' ? createHash('blake2b512').update(bytes).digest() : bytes;
const body = signed.subarray(10);
if (!verify(null, message, publicKey, body) || !verify(null, Buffer.concat([body, Buffer.from(comment, 'utf8')]), publicKey, global)) {
  stop('The signature does not match the file. Servers would refuse this update, so nothing was written.');
}
const signedVersion = comment.split('\t').find((part) => part.startsWith('version:'))?.slice('version:'.length);
if (signedVersion !== version) {
  stop(`The signature is for version ${signedVersion ?? 'nothing'}, not ${version}. Sign the file with --app-version ${version}.`);
}

const notes = notesFile ? read(notesFile, 'utf8').trim() : '';
const manifest = {
  version,
  ...(notes ? { notes } : {}),
  pub_date: new Date().toISOString().replace(/\.\d+Z$/, 'Z'),
  platforms: {
    'linux-x86_64': { url, signature },
  },
};
console.log(JSON.stringify(manifest, null, 2));
