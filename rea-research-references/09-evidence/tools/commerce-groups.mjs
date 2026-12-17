#!/usr/bin/env node
// Compute 4-segment namespace groups (commerce keywords) for seller apps.
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence';
const refs = ['shopee-seller','tokopedia-seller','shopee-buyer','tokopedia-buyer'];
const kw = /(order|product|cart|checkout|payment|address|shipping|fulfill|reverse|voucher|promo|campaign|stock|inventory|sku|store|shop|trade)/i;
const out = [];

for (const ref of refs) {
  const lines = fs.readFileSync(path.join(base,'class-index',ref+'.txt'),'utf8').split('\n').filter(Boolean);
  const groups = {};
  for (const l of lines) {
    if (l.includes('$')) continue;
    const parts = l.split('.');
    if (parts.length < 4) continue;
    const k = parts.slice(0,4).join('.');
    groups[k] = (groups[k]||0)+1;
  }
  const top = Object.entries(groups).filter(([k]) => kw.test(k)).sort((a,b)=>b[1]-a[1]).slice(0,60);
  out.push(`\n### ${ref} (namespace depth 4, commerce keywords)`);
  for (const [k,v] of top) out.push(`${String(v).padStart(6)}  ${k}`);
}
fs.writeFileSync(path.join(base,'class-index','commerce-groups.txt'), out.join('\n') + '\n');
console.log(`written ${path.join(base,'class-index','commerce-groups.txt')} (${out.length} lines)`);
