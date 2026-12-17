// audit-r8-model-fields.mjs
// Purpose: check whether the Tokopedia Seller domain model classes really have
//          obfuscated field names, by scanning their decoded smali for the field
//          declarations and any readable string constants they reference.
//
// ISS-005 claims "R8 obfuscation prevents semantic recovery". This tool tests
// that claim against the actual decoded smali instead of accepting it.
//
// Input (read-only):
//   00-reference-apks/tokopedia-seller/decoded/**/<Class>.smali
//
// Output: 09-evidence/class-index/r8-model-field-audit.txt (+ JSON)
//
// Usage:
//   node audit-r8-model-fields.mjs

import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const decodedRoot = path.join(root, '00-reference-apks/tokopedia-seller/decoded');

// Model classes named in ISS-005.
const TARGETS = [
  'product/data/SKU.smali',
  'product/data/Product.smali',
  'product/data/Price.smali',
  'trade/data/OrderDetailResponse.smali',
  'fulfillment/data/Package.smali',
  'fulfillment/data/LogisticDetail.smali',
  'reverse/data/ReverseSubmitDetail.smali',
];

function walk(dir, out = []) {
  let entries;
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true });
  } catch {
    return out;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) walk(full, out);
    else if (e.name.endsWith('.smali')) out.push(full);
  }
  return out;
}

// Locate each target by its package path suffix rather than assuming one smali_classesN root.
const allSmali = walk(decodedRoot);
const bySuffix = new Map();
for (const f of allSmali) {
  const norm = f.replace(/\\/g, '/');
  for (const t of TARGETS) {
    if (norm.endsWith('/' + t)) {
      if (!bySuffix.has(t)) bySuffix.set(t, []);
      bySuffix.get(t).push(f);
    }
  }
}

function analyze(file) {
  const text = fs.readFileSync(file, 'utf8');
  const lines = text.split(/\r?\n/);

  const fields = [];
  // .field public f123:J  |  .field public priceStr:Ljava/lang/String;
  for (const line of lines) {
    const m = line.match(/^\s*\.field\s+(?:public|private|protected)?\s*(?:static\s+)?(?:final\s+)?([A-Za-z0-9_$]+):(\S+)/);
    if (m) fields.push({ name: m[1], type: m[2] });
  }

  // String constants anywhere in the class, which is what a deserializer would key on.
  const strings = [];
  for (const line of lines) {
    const m = line.match(/const-string(?:-jumbo)?\s+v\d+,\s+"([^"]*)"/);
    if (m) strings.push(m[1]);
  }

  // Obfuscation test: a field is "short" if its name is 1-3 chars, which is what
  // R8 produces. Readable names are 4+ chars of real words.
  const shortFields = fields.filter((f) => f.name.length <= 3);
  const readableFields = fields.filter((f) => f.name.length >= 4);

  return {
    file: path.relative(root, file).replace(/\\/g, '/'),
    bytes: text.length,
    fieldCount: fields.length,
    shortFieldCount: shortFields.length,
    readableFieldCount: readableFields.length,
    fields,
    strings,
    stringCount: strings.length,
  };
}

const results = [];
for (const t of TARGETS) {
  const matches = bySuffix.get(t);
  if (!matches || matches.length === 0) {
    results.push({ target: t, found: false });
    continue;
  }
  for (const file of matches) {
    results.push({ target: t, found: true, ...analyze(file) });
  }
}

const L = [];
L.push('# R8 / model field audit — Tokopedia Seller');
L.push('');
L.push(`Generated: ${new Date().toISOString()}`);
L.push('Generator: 09-evidence/tools/audit-r8-model-fields.mjs');
L.push('');
L.push('Purpose: test the ISS-005 claim that R8 obfuscation prevents semantic field');
L.push('recovery, against the decoded smali rather than assuming it.');
L.push('');
L.push('## Summary');
L.push('');
L.push('| Target class | Found | Fields | Short (1-3 char) | Readable (4+ char) | String constants |');
L.push('|---|---|---:|---:|---:|---:|');
for (const r of results) {
  if (!r.found) {
    L.push(`| ${r.target} | NO | - | - | - | - |`);
    continue;
  }
  L.push(
    `| ${r.target} | yes | ${r.fieldCount} | ${r.shortFieldCount} | ${r.readableFieldCount} | ${r.stringCount} |`
  );
}
L.push('');
L.push('## Field detail');
L.push('');
for (const r of results) {
  if (!r.found) continue;
  L.push(`### ${r.target}`);
  L.push('');
  L.push(`Source: \`${r.file}\` (${r.bytes} bytes)`);
  L.push('');
  if (r.fields.length === 0) {
    L.push('No `.field` declarations found in this file.');
  } else {
    L.push('| Field | Type | Readable? |');
    L.push('|---|---|---|');
    for (const f of r.fields) {
      L.push(`| \`${f.name}\` | \`${f.type}\` | ${f.name.length > 3 ? 'yes' : 'no'} |`);
    }
  }
  L.push('');
  if (r.strings.length) {
    L.push('String constants in class (deserializer keys):');
    L.push('');
    L.push('```text');
    for (const s of r.strings.slice(0, 60)) L.push(s);
    if (r.strings.length > 60) L.push(`... ${r.strings.length - 60} more`);
    L.push('```');
    L.push('');
  }
}

const outDir = path.join(root, '09-evidence/class-index');
fs.writeFileSync(path.join(outDir, 'r8-model-field-audit.txt'), L.join('\n') + '\n', 'utf8');
fs.writeFileSync(path.join(outDir, 'r8-model-field-audit.json'), JSON.stringify(results, null, 2) + '\n', 'utf8');

for (const r of results) {
  if (!r.found) {
    console.log(`NOT_FOUND ${r.target}`);
    continue;
  }
  console.log(
    `${r.target}::fields=${r.fieldCount} short=${r.shortFieldCount} readable=${r.readableFieldCount} strings=${r.stringCount}`
  );
}
