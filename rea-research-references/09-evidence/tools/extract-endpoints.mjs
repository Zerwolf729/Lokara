#!/usr/bin/env node
// Extract API-like path strings from DEX string dumps for all four refs.
// Writes 09-evidence/class-index/endpoints-<ref>.txt
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/raw/dex-strings';
const outDir = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/class-index';
fs.mkdirSync(outDir, { recursive: true });

const refs = ['shopee-buyer','shopee-seller','tokopedia-buyer','tokopedia-seller'];
const pathRe = /^\/[a-z0-9_\-]+(?:\/[a-z0-9_\-{}.:]+)+$/i;

for (const ref of refs) {
  const txt = fs.readFileSync(path.join(base, ref + '.txt'), 'utf8');
  const set = new Set();
  for (const raw of txt.split('\n')) {
    if (!raw || raw.length > 200) continue;
    if (!pathRe.test(raw)) continue;
    // drop asset-like paths
    if (/\.(png|jpe?g|gif|webp|svg|mp4|mp3|so|dex|json|xml|plist|ttf|otf|zip|apk|jar|css|js|html?)$/i.test(raw)) continue;
    if (raw.startsWith('/META-INF')) continue;
    set.add(raw);
  }
  const arr = [...set].sort();
  const out = path.join(outDir, `endpoints-${ref}.txt`);
  fs.writeFileSync(out, arr.join('\n') + '\n');
  console.log(`${ref}: ${arr.length} paths -> ${out}`);
}
