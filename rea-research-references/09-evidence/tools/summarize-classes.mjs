#!/usr/bin/env node
// Summarize REA inspect-android-class Evidence JSON files in a directory.
// Usage: node summarize-classes.mjs <dir>
import fs from 'node:fs';
import path from 'node:path';

const dir = process.argv[2];
if (!dir) { console.error('usage: node summarize-classes.mjs <dir>'); process.exit(2); }

for (const f of fs.readdirSync(dir).filter(x => x.endsWith('.json')).sort()) {
  const p = path.join(dir, f);
  let d;
  try { d = JSON.parse(fs.readFileSync(p, 'utf8').replace(/^﻿/, '')); } catch { console.log(`${f}: unparseable`); continue; }
  const r = d.normalized_result || {};
  if (d.code) { console.log(`${f}: ERROR ${d.code}`); continue; }
  console.log(`\n=== ${r.class_name || f.replace('.json','')} ===`);
  console.log(`kind=${r.kind || '?'} fields=${(r.fields||[]).length} methods=${(r.methods||[]).length} inner=${(r.inner_classes||[]).length}`);
  for (const fld of (r.fields || []).slice(0, 60)) {
    const name = fld.name ?? fld.field_name ?? '?';
    const type = fld.type ?? fld.field_type ?? '';
    console.log(`  F ${type} ${name}`);
  }
}
