// cross-reference-lib-loads.mjs
// Purpose: cross-reference the libraries observed in a runtime log against the
//          static ELF 16 KB audit, so that the runtime risk surface can be
//          scoped to the libraries actually loaded in a tested workflow.
//
// Input (read-only):
//   09-evidence/runtime-logs/<log>            (nativeloader / dlopen lines)
//   09-evidence/raw/elf-16kb-audit/<ref>.json  (static audit result)
//
// Output (new files):
//   09-evidence/raw/elf-16kb-audit/<ref>-runtime-crossref.md
//
// Usage:
//   node cross-reference-lib-loads.mjs --ref shopee-seller --log <path>

import fs from 'node:fs';
import path from 'node:path';

const args = {};
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i];
  if (k && k.startsWith('--')) args[k.slice(2)] = process.argv[i + 1];
}

if (!args.ref || !args.log) {
  console.error('usage: node cross-reference-lib-loads.mjs --ref <ref> --log <logfile>');
  process.exit(2);
}

const root = process.cwd();
const auditPath = path.join(root, '09-evidence/raw/elf-16kb-audit', `${args.ref}.json`);
const logPath = path.resolve(args.log);

const audit = JSON.parse(fs.readFileSync(auditPath, 'utf8'));
const logText = fs.readFileSync(logPath, 'utf8');

const byName = new Map();
for (const lib of audit.libraries) byName.set(lib.library, lib);

// Extract library names seen in the runtime log. Only names that the static
// audit actually knows about are kept, so system libraries do not pollute the
// result and a name in the log that is absent from the audit is reported as a
// separate "not audited" bucket.
const seen = new Set();
for (const m of logText.matchAll(/([A-Za-z0-9_.\-+]+\.so)\b/g)) seen.add(m[1]);

const loadedAppLibs = [];
const notAudited = [];
for (const name of [...seen].sort()) {
  if (byName.has(name)) loadedAppLibs.push(byName.get(name));
  else notAudited.push(name);
}

const failures = loadedAppLibs.filter((l) => (l.findings || []).some((f) => f.check === 'RELRO_ALIGN'));
const compliant = loadedAppLibs.filter((l) => !(l.findings || []).some((f) => f.check === 'RELRO_ALIGN'));

const L = [];
L.push(`# Runtime-vs-static cross-reference — ${args.ref}`);
L.push('');
L.push(`Generated: ${new Date().toISOString()}`);
L.push(`Runtime log: \`${path.relative(root, logPath).replace(/\\/g, '/')}\``);
L.push(`Static audit: \`09-evidence/raw/elf-16kb-audit/${args.ref}.json\``);
L.push('');
L.push('## Scope');
L.push('');
L.push('Libraries named in the runtime log that are also present in the static');
L.push('arm64 ELF audit, split into RELRO-non-compliant and compliant sets.');
L.push('System libraries not shipped by the application are listed separately.');
L.push('');
L.push('## Summary');
L.push('');
L.push('| Metric | Count |');
L.push('|---|---:|');
L.push(`| Application libraries observed loaded | ${loadedAppLibs.length} |`);
L.push(`| Of those, RELRO non-compliant | ${failures.length} |`);
L.push(`| Of those, RELRO compliant | ${compliant.length} |`);
L.push(`| Non-application libraries observed (not audited) | ${notAudited.length} |`);
L.push(`| Application libraries audited statically but not observed loaded | ${audit.summary.librariesAudited - loadedAppLibs.length} |`);
L.push('');
L.push('## Loaded and RELRO non-compliant');
L.push('');
if (failures.length === 0) {
  L.push('None observed in this log window.');
} else {
  L.push('| Library | Relro status | Detail |');
  L.push('|---|---|---|');
  for (const l of failures) {
    const detail = l.findings
      .filter((f) => f.check === 'RELRO_ALIGN')
      .map((f) => f.detail)
      .join('; ')
      .replace(/\|/g, '\\|');
    L.push(`| ${l.library} | ${l.relroStatus} | ${detail} |`);
  }
}
L.push('');
L.push('## Loaded and RELRO compliant');
L.push('');
L.push(compliant.map((l) => `- ${l.library} (${l.relroStatus})`).join('\n') || 'None.');
L.push('');
L.push('## Non-application libraries observed');
L.push('');
L.push(notAudited.map((n) => `- ${n}`).join('\n') || 'None.');
L.push('');

const outPath = path.join(
  root,
  '09-evidence/raw/elf-16kb-audit',
  `${args.ref}-runtime-crossref.md`
);
fs.writeFileSync(outPath, L.join('\n') + '\n', 'utf8');

console.log(
  `loaded=${loadedAppLibs.length} noncompliant=${failures.length} compliant=${compliant.length} system=${notAudited.length}`
);
for (const l of failures) console.log(`NONCOMPLIANT_LOADED ${l.library}`);
