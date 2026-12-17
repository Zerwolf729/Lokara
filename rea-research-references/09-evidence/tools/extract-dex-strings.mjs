#!/usr/bin/env node
// Extract DEX string-table strings from all classes*.dex under one app's dex dir.
// Usage: node extract-dex-strings.mjs <dex-dir> [out-dir-or-file]
// Default out: <dex-dir>/../dex-strings-merged.txt
import fs from 'node:fs';
import path from 'node:path';

const dexDir = process.argv[2];
const outArg = process.argv[3];
if (!dexDir || !fs.existsSync(dexDir)) {
  console.error('usage: node extract-dex-strings.mjs <dex-dir> [out-dir-or-file]');
  process.exit(2);
}

const files = fs.readdirSync(dexDir).filter(f => /^classes\d*\.dex$/.test(f)).sort();
if (files.length === 0) { console.error(`no dex files in ${dexDir}`); process.exit(1); }

let total = 0;
const lines = [];
for (const f of files) {
  const buf = fs.readFileSync(path.join(dexDir, f));
  if (!buf.subarray(0,4).toString('latin1').startsWith('dex\n')) continue;
  const stringIdsSize = buf.readUInt32LE(56);
  const stringIdsOff = buf.readUInt32LE(60);
  const readUleb = (pos) => { let r=0,sh=0,b; do{b=buf[pos++]; r|=(b&0x7f)<<sh; sh+=7;} while(b&0x80); return [r>>>0,pos]; };
  for (let i=0;i<stringIdsSize;i++){
    const strOff = buf.readUInt32LE(stringIdsOff + i*4);
    const [,dp] = readUleb(strOff);
    let end=dp; while(buf[end]!==0) end++;
    lines.push(buf.subarray(dp,end).toString('utf8'));
    total++;
  }
}

let outFile;
if (outArg) {
  fs.mkdirSync(path.dirname(outArg), { recursive: true });
  outFile = outArg;
} else {
  fs.mkdirSync(dexDir, { recursive: true });
  outFile = path.join(dexDir, '..', path.basename(dexDir) + '-dex-strings.txt');
}
fs.writeFileSync(outFile, lines.join('\n')+'\n');
console.error(`${path.basename(dexDir)}: ${total} strings -> ${outFile}`);
