// recover-r8-semantics.mjs
// Purpose: build a confidence-ranked field-semantic map for the R8-obfuscated
//          Tokopedia Seller model classes by matching the field's obfuscated
//          name to the semantic key that the class's own toString() prints.
//
// Why this works: even after R8 renames fields to `a`, `b`, `c`, the generated
// toString() method still concatenates a literal key such as `SKU(id=` with the
// field. That literal is the original semantic name. Matching the order of the
// literal keys to the order of field accesses in the same method recovers the
// meaning of each obfuscated field without the mapping file.
//
// Input (read-only): decoded smali for the model classes.
// Output: 09-evidence/class-index/r8-semantic-map.txt and .json
//
// Usage:
//   node recover-r8-semantics.mjs

import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const decodedRoot = path.join(root, '00-reference-apks/tokopedia-seller/decoded');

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

function parseFieldDeclarations(text) {
  const out = [];
  for (const line of text.split(/\r?\n/)) {
    const m = line.match(/^\s*\.field\s+(?:public|private|protected)?\s*(?:static\s+)?(?:final\s+)?([A-Za-z0-9_$]+):(\S+)/);
    if (m) out.push({ name: m[1], type: m[2] });
  }
  return out;
}

// Extract the ordered semantic keys printed in the class's toString method.
function extractToStringKeys(text) {
  // The keys appear as literal strings that contain `<Class>(fieldName=` or
  // `, fieldName=`. Capture every such literal, in file order.
  const keys = [];
  const re = /const-string(?:-jumbo)?\s+v\d+,\s+"([^"]*)"/g;
  let m;
  while ((m = re.exec(text)) !== null) {
    const s = m[1];
    // Matches `SKU(id=` or `, sellerSku=` or `)`-only terminator.
    const classMatch = s.match(/^([A-Za-z_$][A-Za-z0-9_$]*)\(([A-Za-z_$][A-Za-z0-9_$]*)=\s*$/);
    const fieldMatch = s.match(/^,\s*([A-Za-z_$][A-Za-z0-9_$]*)=\s*$/);
    if (classMatch) {
      keys.push({ className: classMatch[1], field: classMatch[2], literal: s });
    } else if (fieldMatch) {
      keys.push({ field: fieldMatch[1], literal: s });
    }
  }
  return keys;
}

// In a toString() body the pattern is:
//   const-string vN, "..., fieldName="
//   ... StringBuilder.append(...)
//   iget-object vX, p0, Lpkg/Class;->a:Ljava/lang/String;
//   ... StringBuilder.append(vX)
// so each field-access after a key literal belongs to that key.
function mapKeysToFields(text, fieldDecls) {
  const keys = extractToStringKeys(text);
  const mapped = [];
  const lines = text.split(/\r?\n/);

  // Track the most recent key literal and the most recent iget-object, which is
  // what ties a key to its obfuscated field name.
  let pendingKey = null;
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const str = line.match(/const-string(?:-jumbo)?\s+v\d+,\s+"([^"]*)"/);
    if (str) {
      const s = str[1];
      const classMatch = s.match(/^([A-Za-z_$][A-Za-z0-9_$]*)\(([A-Za-z_$][A-Za-z0-9_$]*)=\s*$/);
      const fieldMatch = s.match(/^,\s*([A-Za-z_$][A-Za-z0-9_$]*)=\s*$/);
      if (classMatch) pendingKey = { field: classMatch[2], className: classMatch[1] };
      else if (fieldMatch) pendingKey = { field: fieldMatch[1] };
      continue;
    }
    if (!pendingKey) continue;

    const ig = line.match(
      /(?:iget-object|iget-boolean|iget|iget-long|iget-int|iget-wide|iget-short|iget-byte|iget-char)\s+[^,]+,\s*[^,]+,\s*[^;]+;->([A-Za-z0-9_$]+):/
    );
    if (ig) {
      const obf = ig[1];
      const decl = fieldDecls.find((d) => d.name === obf);
      mapped.push({
        semanticName: pendingKey.field,
        obfuscatedName: obf,
        type: decl ? decl.type : null,
        className: pendingKey.className || null,
        source: 'toString',
      });
      pendingKey = null;
    }
  }
  return mapped;
}

function analyze(file) {
  const text = fs.readFileSync(file, 'utf8');
  const fields = parseFieldDeclarations(text);
  const mapping = mapKeysToFields(text, fields);
  const unmapped = fields.filter((f) => f.name !== 'CREATOR' && !mapping.some((m) => m.obfuscatedName === f.name));
  return {
    file: path.relative(root, file).replace(/\\/g, '/'),
    fieldCount: fields.length,
    mappedCount: mapping.length,
    unmappedCount: unmapped.length,
    mapping,
    unmapped: unmapped.map((f) => ({ name: f.name, type: f.type })),
  };
}

const results = [];
for (const t of TARGETS) {
  const matches = bySuffix.get(t);
  if (!matches) {
    results.push({ target: t, found: false });
    continue;
  }
  for (const f of matches) results.push({ target: t, found: true, ...analyze(f) });
}

const L = [];
L.push('# R8 semantic field map — Tokopedia Seller');
L.push('');
L.push(`Generated: ${new Date().toISOString()}`);
L.push('Generator: 09-evidence/tools/recover-r8-semantics.mjs');
L.push('');
L.push('Method: match each obfuscated field name to the semantic key printed by the');
L.push('class\'s own `toString()` method. R8 renames the field but keeps the string');
L.push('literal, so the original semantic name is recoverable without the mapping');
L.push('file. This is structural inference from the class\'s own code, not a guess.');
L.push('');
L.push('## Summary');
L.push('');
L.push('| Class | Fields | Mapped | Unmapped |');
L.push('|---|---:|---:|---:|');
for (const r of results) {
  if (!r.found) {
    L.push(`| ${r.target} | not found | - | - |`);
    continue;
  }
  L.push(`| ${r.target} | ${r.fieldCount} | ${r.mappedCount} | ${r.unmappedCount} |`);
}
L.push('');
L.push('## Field semantics');
L.push('');
for (const r of results) {
  if (!r.found) continue;
  L.push(`### ${r.target}`);
  L.push('');
  if (r.mapping.length === 0) {
    L.push('No semantic keys recovered.');
  } else {
    L.push('| Obfuscated | Semantic | Type | Source |');
    L.push('|---|---|---|---|');
    for (const m of r.mapping) {
      L.push(`| \`${m.obfuscatedName}\` | **${m.semanticName}** | \`${m.type || '?'}\` | ${m.source} |`);
    }
  }
  L.push('');
  if (r.unmapped.length) {
    L.push('Fields without a semantic key (kept as UNKNOWN):');
    L.push('');
    L.push('| Obfuscated | Type |');
    L.push('|---|---|');
    for (const f of r.unmapped) L.push(`| \`${f.name}\` | \`${f.type}\` |`);
    L.push('');
  }
}

const outDir = path.join(root, '09-evidence/class-index');
fs.writeFileSync(path.join(outDir, 'r8-semantic-map.txt'), L.join('\n') + '\n', 'utf8');
fs.writeFileSync(path.join(outDir, 'r8-semantic-map.json'), JSON.stringify(results, null, 2) + '\n', 'utf8');

for (const r of results) {
  if (!r.found) {
    console.log(`NOT_FOUND ${r.target}`);
    continue;
  }
  console.log(`${r.target}: mapped=${r.mappedCount}/${r.fieldCount}`);
}
