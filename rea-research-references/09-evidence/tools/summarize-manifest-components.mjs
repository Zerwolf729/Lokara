// summarize-manifest-components.mjs
// Read the per-reference component inventories produced by
// extract-manifest-components.mjs and write one compact comparison file.
//
// Output: 09-evidence/class-index/manifest-comparison.txt

import fs from 'fs';
import path from 'path';

const root = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything';
const refs = ['shopee-buyer', 'shopee-seller', 'tokopedia-buyer', 'tokopedia-seller'];

function read(ref) {
  const p = path.join(root, '09-evidence/class-index', 'manifest-components-' + ref + '.txt');
  return fs.readFileSync(p, 'utf8');
}

function section(txt, name, next) {
  const start = txt.indexOf('## ' + name);
  if (start === -1) return '';
  const end = txt.indexOf('## ' + next, start);
  return end === -1 ? txt.slice(start) : txt.slice(start, end);
}

function linesMatching(txt, re) {
  return txt.split(/\r?\n/).filter((l) => re.test(l)).map((l) => l.trim()).filter(Boolean);
}

const out = [];
out.push('# Manifest comparison — four reference APKs');
out.push('# Generated: ' + new Date().toISOString());
out.push('# Source: 09-evidence/class-index/manifest-components-*.txt');
out.push('# Note: base APK manifests only; split APKs add their own components.');
out.push('');

out.push('## Component counts');
for (const r of refs) {
  const txt = read(r);
  const counts = linesMatching(txt, /^(activity|activity-alias|service|receiver|provider)(_total|_exported)=|activity_including_alias=|intent_filter_blocks=/);
  out.push('');
  out.push('### ' + r);
  for (const c of counts) out.push(c);
}

out.push('');
out.push('## Application classes');
for (const r of refs) {
  const txt = read(r);
  const app = linesMatching(txt, /^application\.(name|theme|networkSecurityConfig|allowBackup|largeHeap|extractNativeLibs)=/);
  out.push('');
  out.push('### ' + r);
  for (const a of app) out.push(a);
}

out.push('');
out.push('## Launcher activities');
for (const r of refs) {
  const txt = read(r);
  out.push('');
  out.push('### ' + r);
  for (const l of linesMatching(txt, /^LAUNCHER /)) out.push(l);
}

out.push('');
out.push('## Deep link schemes and hosts');
for (const r of refs) {
  const txt = read(r);
  const schemes = linesMatching(txt, /^SCHEME /);
  const hosts = linesMatching(txt, /^HOST /);
  const paths = linesMatching(txt, /^PATH /);
  out.push('');
  out.push('### ' + r);
  out.push('schemes: ' + schemes.map((s) => s.slice(7)).join(', '));
  out.push('hosts: ' + hosts.map((s) => s.slice(5)).join(', '));
  if (paths.length) out.push('path_prefixes: ' + paths.map((s) => s.slice(5)).join(', '));
}

out.push('');
out.push('## Exported activities (all references)');
for (const r of refs) {
  const txt = read(r);
  const block = section(txt, 'Exported components', 'All components');
  const acts = linesMatching(block, /^ACTIVITY /);
  out.push('');
  out.push('### ' + r + ' (' + acts.length + ')');
  for (const a of acts) out.push(a);
}

out.push('');
out.push('## Exported providers and services');
for (const r of refs) {
  const txt = read(r);
  const block = section(txt, 'Exported components', 'All components');
  const others = linesMatching(block, /^(PROVIDER|SERVICE) /);
  out.push('');
  out.push('### ' + r);
  for (const o of others) out.push(o);
}

const outPath = path.join(root, '09-evidence/class-index/manifest-comparison.txt');
fs.writeFileSync(outPath, out.join('\n') + '\n', 'utf8');
console.log('written ' + outPath);
