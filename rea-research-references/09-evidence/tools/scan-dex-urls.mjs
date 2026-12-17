#!/usr/bin/env node
// Scan DEX string files for URL/host/path evidence. Writes markdown table to 09-evidence/raw/dex-strings/urls-<ref>.txt
// Prints top hits per ref.
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/raw/dex-strings';
const refs = ['shopee-buyer','shopee-seller','tokopedia-buyer','tokopedia-seller'];

const urlRe = /^https?:\/\/[a-z0-9.-]+\.[a-z]{2,}([/?#].*)?$/i;
const hostRe = /^[a-z0-9-]+(?:\.[a-z0-9-]+)+\.[a-z]{2,}$/i;
const apiPathRe = /^\/[a-z0-9_\-\/.]{3,80}$/;

for (const ref of refs) {
  const file = path.join(base, ref + '.txt');
  const text = fs.readFileSync(file, 'utf8');
  const lines = text.split('\n');
  const hosts = new Map();
  const apis = new Map();
  for (const s of lines) {
    if (!s) continue;
    let m = s.match(urlRe);
    if (m) {
      const u = new URL(s);
      hosts.set(u.host, (hosts.get(u.host)||0)+1);
      if (u.pathname !== '/' && u.pathname.length < 80) {
        apis.set(u.host + u.pathname, s);
      }
    } else if (hostRe.test(s)) {
      hosts.set(s, (hosts.get(s)||0)+1);
    } else if (apiPathRe.test(s) && !/^[\/].*\.png|jpg|jpeg|gif|webp|mp4|json|xml|plist|properties|so|dex/i.test(s)) {
      apis.set(s, s);
    }
  }
  const hostArr = [...hosts.entries()].sort((a,b)=>b[1]-a[1]);
  const topHosts = hostArr.slice(0, 60);
  const apiArr = [...apis.entries()].sort((a,b)=>a[0].localeCompare(b[0])).slice(0, 200);

  const out = path.join(base, `urls-${ref}.txt`);
  let w = '';
  w += `# URL and API path evidence — ${ref}\n# Source: DEX string table (static), ${lines.length} strings\n\n`;
  w += `## Hosts (count = distinct string occurrences)\n`;
  for (const [h,c] of topHosts) w += `${String(c).padStart(5)}  ${h}\n`;
  w += `\n## Sample API paths (first 200 alphabetical)\n`;
  for (const [p,ex] of apiArr) w += `${p}\n`;
  w += `\nTotal distinct hosts: ${hostArr.length}\nTotal API-like path strings: ${apis.size}\n`;
  fs.writeFileSync(out, w);
  console.log(`${ref}: hosts=${hostArr.length} apiPaths=${apis.size} -> ${out}`);
  // print a few highlights
  for (const [h,c] of topHosts.slice(0,15)) console.log(`   ${h}`);
}
