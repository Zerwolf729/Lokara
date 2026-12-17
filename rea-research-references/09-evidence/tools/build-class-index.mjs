#!/usr/bin/env node
// Combine class names from all DEX files of one reference app into 09-evidence/class-index/<ref>.txt
import fs from 'node:fs';
import path from 'node:path';

const root = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/00-reference-apks';
const dirs = [
  ['shopee-buyer', '3.87.12'],
  ['shopee-seller', '3.62.74'],
  ['tokopedia-buyer', '45.4.5'],
  ['tokopedia-seller', '11.3.1']
];

const outDir = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/class-index';
fs.mkdirSync(outDir, { recursive: true });

for (const [dir, ver] of dirs) {
  const dexDir = path.join(root, dir, 'extracted', ver, 'dex');
  const files = fs.readdirSync(dexDir).filter(f => /^classes\d*\.dex$/.test(f)).sort();
  const names = new Set();
  for (const f of files) {
    const buf = fs.readFileSync(path.join(dexDir, f));
    // string ids
    const stringIdsSize = buf.readUInt32LE(56);
    const stringIdsOff = buf.readUInt32LE(60);
    const readUleb = (pos) => {
      let result = 0, shift = 0, byte;
      do { byte = buf[pos++]; result |= (byte & 0x7f) << shift; shift += 7; } while (byte & 0x80);
      return [result >>> 0, pos];
    };
    for (let i = 0; i < stringIdsSize; i++) {
      const strOff = buf.readUInt32LE(stringIdsOff + i * 4);
      const [, dataPos] = readUleb(strOff);
      let end = dataPos; while (buf[end] !== 0) end++;
      const s = buf.subarray(dataPos, end).toString('utf8');
      if (s.length > 2 && s[0] === 'L' && s.endsWith(';') && !s.includes('[')) {
        const cls = s.slice(1, -1).replace(/\//g, '.');
        if (/^[A-Za-z_$][A-Za-z0-9_$]*(\.[A-Za-z0-9_$]+)*$/.test(cls)) names.add(cls);
      }
    }
  }
  const out = [...names].sort();
  fs.writeFileSync(path.join(outDir, dir + '.txt'), out.join('\n') + '\n');
  console.log(dir, 'classes:', out.length);
}
