// probe-kom-container.mjs
// Purpose: characterize the two non-ELF `\x7fKOM` containers found under
//          Tokopedia Buyer lib/arm64-v8a without executing or unpacking
//          untrusted content.
//
// Input (read-only):
//   00-reference-apks/tokopedia-buyer/decoded/config.arm64_v8a/lib/arm64-v8a/{liblynxsuit,libmedia}.so
//
// Output: JSON on stdout. Nothing is written to disk.
//
// Usage:
//   node probe-kom-container.mjs <library-dir>

import fs from 'node:fs';
import path from 'node:path';

const dir = process.argv[2];
if (!dir) {
  console.error('usage: node probe-kom-container.mjs <library-dir>');
  process.exit(2);
}

// Container/compression signatures that could plausibly wrap a native payload.
const SIGNATURES = [
  ['zstd', Buffer.from([0x28, 0xb5, 0x2f, 0xfd])],
  ['zstd-skippable', Buffer.from([0x50, 0x2a, 0x4d, 0x18])],
  ['gzip', Buffer.from([0x1f, 0x8b])],
  ['zip', Buffer.from([0x50, 0x4b, 0x03, 0x04])],
  ['elf', Buffer.from([0x7f, 0x45, 0x4c, 0x46])],
  ['oat', Buffer.from('oat\n')],
  ['vdex', Buffer.from('vdex')],
  ['dex', Buffer.from('dex\n')],
  ['lz4', Buffer.from([0x04, 0x22, 0x4d, 0x18])],
  ['xz', Buffer.from([0xfd, 0x37, 0x7a, 0x58, 0x5a, 0x00])],
  ['bzip2', Buffer.from([0x42, 0x5a, 0x68])],
];

function entropy(buf) {
  const hist = new Array(256).fill(0);
  for (const v of buf) hist[v]++;
  let H = 0;
  for (const c of hist) {
    if (c) {
      const p = c / buf.length;
      H -= p * Math.log2(p);
    }
  }
  return H;
}

function allOffsets(buf, sig, limit = 8) {
  const out = [];
  let pos = 0;
  while (out.length < limit) {
    const i = buf.indexOf(sig, pos);
    if (i === -1) break;
    out.push(i);
    pos = i + 1;
  }
  return out;
}

const targets = ['liblynxsuit.so', 'libmedia.so'];
const report = [];

for (const name of targets) {
  const file = path.join(dir, name);
  const buf = fs.readFileSync(file);

  const header = buf.subarray(0, 32);
  const headerFields = {
    magic: header.subarray(0, 4).toString('latin1'),
    magicHex: header.subarray(0, 4).toString('hex'),
    byte4: header[4],
    // Bytes 8..15 look like a random value repeated across both files at the
    // same offsets, which suggests a per-container identifier, not a version.
    u64_at_8: header.readBigUInt64LE(8).toString(16),
    u32_at_16: header.readUInt32LE(16).toString(16),
    u32_at_20: header.readUInt32LE(20).toString(16),
  };

  const hits = {};
  for (const [label, sig] of SIGNATURES) {
    const offsets = allOffsets(buf, sig);
    if (offsets.length) hits[label] = offsets.map((o) => '0x' + o.toString(16));
  }

  // A compressed body has no long runs of the same byte and no printable
  // structure. Measure the longest run of an identical byte to detect padding.
  let longestRun = 1;
  let run = 1;
  for (let i = 1; i < buf.length; i++) {
    if (buf[i] === buf[i - 1]) {
      run++;
      if (run > longestRun) longestRun = run;
    } else run = 1;
  }

  report.push({
    name,
    size: buf.length,
    entropy: Number(entropy(buf).toFixed(4)),
    longestIdenticalByteRun: longestRun,
    headerFields,
    signatures: hits,
  });
}

console.log(JSON.stringify({ dir, containers: report }, null, 2));
