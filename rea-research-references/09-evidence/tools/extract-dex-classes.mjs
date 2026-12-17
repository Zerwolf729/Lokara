// Extract class-name inventory directly from a DEX file's string table.
// Usage: node extract-dex-classes.mjs <classes.dex> [outfile]
// Reads DEX type descriptors (Lcom/...) and prints one binary class name per line.
import fs from 'node:fs';
import path from 'node:path';

const dexPath = process.argv[2];
if (!dexPath) {
  console.error('usage: node extract-dex-classes.mjs <classes.dex> [outfile]');
  process.exit(2);
}

const buf = fs.readFileSync(dexPath);
const magic = buf.subarray(0, 8).toString('latin1');
if (!magic.startsWith('dex\n')) {
  console.error(`not a DEX file: ${magic}`);
  process.exit(1);
}

// DEX header field offsets (little-endian uint32)
const stringIdsSize = buf.readUInt32LE(56);
const stringIdsOff = buf.readUInt32LE(60);

function readUleb128(pos) {
  let result = 0;
  let shift = 0;
  let byte;
  do {
    byte = buf[pos++];
    result |= (byte & 0x7f) << shift;
    shift += 7;
  } while (byte & 0x80);
  return [result >>> 0, pos];
}

const classes = new Set();
for (let i = 0; i < stringIdsSize; i++) {
  const strOff = buf.readUInt32LE(stringIdsOff + i * 4);
  const [, dataPos] = readUleb128(strOff);
  let end = dataPos;
  while (buf[end] !== 0) end++;
  const s = buf.subarray(dataPos, end).toString('utf8');
  if (s.length > 2 && s[0] === 'L' && s[s.length - 1] === ';' && !s.includes('[')) {
    const cls = s.slice(1, -1).replace(/\//g, '.');
    // keep only plausible class names (no whitespace, no odd chars)
    if (/^[A-Za-z_$][A-Za-z0-9_$]*(\.[A-Za-z0-9_$]+)*$/.test(cls)) classes.add(cls);
  }
}

const out = [...classes].sort();
const text = out.join('\n') + '\n';
if (process.argv[3]) {
  fs.writeFileSync(process.argv[3], text);
  console.log(`${path.basename(dexPath)}: ${out.length} classes -> ${process.argv[3]}`);
} else {
  process.stdout.write(text);
}
