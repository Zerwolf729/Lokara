#!/usr/bin/env node
// Namespace statistics per reference app from 09-evidence/class-index/*.txt
// Prints top-level 2/3/4 segment groups with counts and top-3 examples.
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/class-index';
const refs = [
  ['shopee-buyer', '3.87.12'],
  ['shopee-seller', '3.62.74'],
  ['tokopedia-buyer', '45.4.5'],
  ['tokopedia-seller', '11.3.1']
];

const result = {};
for (const [ref, ver] of refs) {
  const p = path.join(base, ref + '.txt');
  if (!fs.existsSync(p)) continue;
  const lines = fs.readFileSync(p, 'utf8').split('\n').filter(Boolean);
  const g2 = {}, g3 = {}, g4 = {};
  const examples = { g2: {}, g3: {}, g4: {} };
  for (const cls of lines) {
    const parts = cls.split('.');
    const k2 = parts.length >= 2 ? parts.slice(0,2).join('.') : cls;
    const k3 = parts.length >= 3 ? parts.slice(0,3).join('.') : k2;
    const k4 = parts.length >= 4 ? parts.slice(0,4).join('.') : k3;
    g2[k2] = (g2[k2]||0)+1;
    g3[k3] = (g3[k3]||0)+1;
    g4[k4] = (g4[k4]||0)+1;
    for (const [k, m] of [[k2, examples.g2],[k3, examples.g3],[k4, examples.g4]]) {
      if (!m[k]) m[k] = [];
      if (m[k].length < 4) m[k].push(cls);
    }
  }
  result[ref] = {
    total: lines.length,
    version: ver,
    top10_two: Object.entries(g2).sort((a,b)=>b[1]-a[1]).slice(0,10),
    top25_three: Object.entries(g3).sort((a,b)=>b[1]-a[1]).slice(0,25),
    top40_four: Object.entries(g4).sort((a,b)=>b[1]-a[1]).slice(0,40),
    g2_examples: examples.g2,
    g3_examples: examples.g3,
    g4_examples: examples.g4,
    totalGroups: { two: Object.keys(g2).length, three: Object.keys(g3).length, four: Object.keys(g4).length }
  };
}

fs.writeFileSync(path.join(base, 'namespace-stats.json'), JSON.stringify(result, null, 1));

// print top-10 two-segment and top-25 three-segment groups
for (const [ref] of refs) {
  const r = result[ref];
  if (!r) continue;
  console.log(`\n=== ${ref} (total=${r.total}) ===`);
  console.log('Two-segment groups:');
  for (const [k,v] of r.top10_two) {
    console.log(`  ${v}  ${k}   e.g. ${(r.g2_examples[k]||[]).slice(0,2).join(', ')}`);
  }
  console.log('Three-segment groups:');
  for (const [k,v] of r.top25_three) {
    console.log(`  ${v}  ${k}   e.g. ${(r.g3_examples[k]||[]).slice(0,1).join(', ')}`);
  }
}
