// native-symbol-survey.mjs
// Purpose: PHASE-07 AND-002/AND-003/AND-004 evidence. For each reference
//          application's arm64-v8a native libraries, record ABI/ELF architecture,
//          exported symbol counts, and JNI entry points (Java_* exports).
//
// This is static ELF symbol-table analysis only. It does not execute anything and
// does not decompile function bodies. A JNI export proves a native method exists;
// it does not prove the method was called at runtime.
//
// Input (read-only): 00-reference-apks/<ref>/decoded/config.arm64_v8a/lib/arm64-v8a/*.so
// Output:            09-evidence/raw/native-symbols/<ref>.json and summary MD
//
// Usage:
//   node native-symbol-survey.mjs --readelf <llvm-readelf.exe> --ref <ref> --dir <libdir>

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const args = {};
for (let i = 2; i < process.argv.length; i += 2) {
  const k = process.argv[i];
  if (k && k.startsWith('--')) args[k.slice(2)] = process.argv[i + 1];
}

if (!args.readelf || !args.ref || !args.dir) {
  console.error('usage: node native-symbol-survey.mjs --readelf <exe> --ref <ref> --dir <libdir>');
  process.exit(2);
}

const libDir = path.resolve(args.dir);
const readelf = path.resolve(args.readelf);

function elfHeader(file) {
  try {
    const out = execFileSync(readelf, ['-h', file], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 });
    const cls = out.match(/Class:\s+(\S+)/);
    const machine = out.match(/Machine:\s+(.+)/);
    const type = out.match(/Type:\s+(\S+)/);
    return {
      class: cls ? cls[1].trim() : null,
      machine: machine ? machine[1].trim() : null,
      type: type ? type[1].trim() : null,
    };
  } catch {
    return { class: null, machine: null, type: null, error: 'not-elf' };
  }
}

function dynSymbols(file) {
  let out;
  try {
    out = execFileSync(readelf, ['--dyn-syms', '-W', file], {
      encoding: 'utf8',
      maxBuffer: 64 * 1024 * 1024,
    });
  } catch {
    return { exported: 0, undefined: 0, jni: [], jniCount: 0 };
  }

  let exported = 0;
  let undef = 0;
  const jni = [];

  for (const line of out.split(/\r?\n/)) {
    // Num: Value Size Type Bind Vis Ndx Name
    const m = line.match(/^\s*\d+:\s+[0-9a-f]+\s+\d+\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s*$/);
    if (!m) continue;
    const [, type, bind, vis, ndx, name] = m;
    if (type === 'FUNC' && ndx !== 'UND') {
      if (vis === 'DEFAULT' && (bind === 'GLOBAL' || bind === 'WEAK')) exported++;
      if (name.startsWith('Java_') || name.startsWith('JNI_OnLoad')) jni.push(name);
    }
    if (ndx === 'UND') undef++;
  }

  return { exported, undefined: undef, jni, jniCount: jni.length };
}

const files = fs
  .readdirSync(libDir)
  .filter((f) => f.endsWith('.so'))
  .sort();

const results = [];
for (const name of files) {
  const file = path.join(libDir, name);
  const hdr = elfHeader(file);
  if (hdr.error) {
    results.push({ library: name, isElf: false, note: hdr.error });
    continue;
  }
  const syms = dynSymbols(file);
  results.push({
    library: name,
    isElf: true,
    class: hdr.class,
    machine: hdr.machine,
    type: hdr.type,
    exportedFunctions: syms.exported,
    undefinedSymbols: syms.undefined,
    jniExportCount: syms.jniCount,
    jniExports: syms.jni.slice(0, 40),
  });
}

const elfLibs = results.filter((r) => r.isElf);
const withJni = elfLibs.filter((r) => r.jniExportCount > 0);

const summary = {
  generatedAt: new Date().toISOString(),
  ref: args.ref,
  libraryDir: libDir,
  totalEntries: results.length,
  elfLibraries: elfLibs.length,
  nonElfEntries: results.length - elfLibs.length,
  librariesWithJni: withJni.length,
  totalJniExports: withJni.reduce((a, r) => a + r.jniExportCount, 0),
  totalExportedFunctions: elfLibs.reduce((a, r) => a + (r.exportedFunctions || 0), 0),
  architectures: [...new Set(elfLibs.map((r) => `${r.class}/${r.machine}`))],
};

const outDir = path.join(process.cwd(), '09-evidence/raw/native-symbols');
fs.mkdirSync(outDir, { recursive: true });

const payload = { summary, libraries: results };
fs.writeFileSync(path.join(outDir, `${args.ref}.json`), JSON.stringify(payload, null, 2) + '\n', 'utf8');

const L = [];
L.push(`# Native symbol survey — ${args.ref}`);
L.push('');
L.push(`Generated: ${summary.generatedAt}`);
L.push(`Library dir: \`${path.relative(process.cwd(), libDir).replace(/\\/g, '/')}\``);
L.push('Method: `llvm-readelf -h` for architecture, `llvm-readelf --dyn-syms -W` for dynamic symbols.');
L.push('A `Java_*` or `JNI_OnLoad` export proves a JNI entry point exists in the binary.');
L.push('It does not prove the entry point was invoked at runtime.');
L.push('');
L.push('## Summary');
L.push('');
L.push('| Metric | Value |');
L.push('|---|---:|');
L.push(`| Entries in lib dir | ${summary.totalEntries} |`);
L.push(`| ELF libraries | ${summary.elfLibraries} |`);
L.push(`| Non-ELF entries | ${summary.nonElfEntries} |`);
L.push(`| Architectures | ${summary.architectures.join(', ')} |`);
L.push(`| Libraries exporting JNI symbols | ${summary.librariesWithJni} |`);
L.push(`| Total JNI exports | ${summary.totalJniExports} |`);
L.push(`| Total exported functions | ${summary.totalExportedFunctions} |`);
L.push('');
L.push('## Libraries with JNI exports');
L.push('');
if (withJni.length === 0) {
  L.push('None.');
} else {
  L.push('| Library | JNI exports | Exported funcs | Machine | Sample exports |');
  L.push('|---|---:|---:|---|---|');
  const sorted = [...withJni].sort((a, b) => b.jniExportCount - a.jniExportCount);
  for (const r of sorted) {
    const sample = r.jniExports.slice(0, 3).join('<br>').replace(/\|/g, '\\|');
    L.push(`| ${r.library} | ${r.jniExportCount} | ${r.exportedFunctions} | ${r.machine} | ${sample} |`);
  }
}
L.push('');
L.push('## Non-ELF entries');
L.push('');
const nonElf = results.filter((r) => !r.isElf);
L.push(nonElf.length ? nonElf.map((r) => `- ${r.library} (${r.note})`).join('\n') : 'None.');
L.push('');

fs.writeFileSync(path.join(outDir, `${args.ref}.md`), L.join('\n') + '\n', 'utf8');

console.log(
  JSON.stringify({
    ref: summary.ref,
    elf: summary.elfLibraries,
    nonElf: summary.nonElfEntries,
    withJni: summary.librariesWithJni,
    jniExports: summary.totalJniExports,
  })
);
