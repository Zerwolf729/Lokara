// audit-elf-16kb.mjs
// Static ELF 16 KB page-size compatibility audit for Android arm64-v8a shared libraries.
//
// Implements the checks described in:
//   https://developer.android.com/guide/practices/page-sizes
//
// What it checks, per library:
//   1. ELF LOAD segment p_align must be >= 16384 (0x4000) for 16 KB devices.
//   2. Every writable (RW) LOAD segment must be page-aligned in both p_vaddr and
//      p_offset relative to the 16 KB page size.
//   3. GNU_RELRO must end on a 16 KB page boundary, OR the remainder of the
//      containing writable LOAD segment after RELRO must be padding only (no
//      writable sections following it).
//
// This is a static alignment audit. It does not prove runtime behavior and it does
// not replace a runtime test on a 16 KB device.
//
// Usage:
//   node -I audit-elf-16kb.mjs --readelf <path-to-llvm-readelf.exe> --dir <libdir> [--out <file.json>]
//
// Outputs JSON lines to stdout and, when --out is given, a JSON document.

import { execFileSync } from 'node:child_process';
import { readdirSync, writeFileSync, statSync } from 'node:fs';
import path from 'node:path';

const PAGE_16K = 0x4000;

function parseArgs(argv) {
  const out = {};
  for (let i = 2; i < argv.length; i += 2) {
    const k = argv[i];
    const v = argv[i + 1];
    if (!k || !k.startsWith('--')) continue;
    out[k.slice(2)] = v;
  }
  return out;
}

const args = parseArgs(process.argv);

if (!args.readelf || !args.dir) {
  console.error('usage: node audit-elf-16kb.mjs --readelf <llvm-readelf.exe> --dir <libdir> [--out file.json]');
  process.exit(2);
}

function readelfProgramHeaders(readelf, file) {
  const text = execFileSync(readelf, ['-Wl', file], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 });
  const segments = [];
  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.trim();
    // LOAD           0x000000 0x0000000000000000 0x0000000000000000 0x000bf0 0x000bf0 R E 0x4000
    const m = line.match(/^(LOAD|GNU_RELRO)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+0x([0-9a-f]+)\s+([RWE ]+?)\s+0x([0-9a-f]+)$/);
    if (!m) continue;
    segments.push({
      type: m[1],
      offset: parseInt(m[2], 16),
      vaddr: parseInt(m[3], 16),
      filesz: parseInt(m[5], 16),
      memsz: parseInt(m[6], 16),
      flags: m[7].trim(),
      align: parseInt(m[8], 16),
    });
  }
  return segments;
}

function auditLibrary(readelf, file) {
  const name = path.basename(file);
  const segments = readelfProgramHeaders(readelf, file);
  const loads = segments.filter((s) => s.type === 'LOAD');
  const relro = segments.find((s) => s.type === 'GNU_RELRO');

  const findings = [];

  const writableLoads = loads.filter((s) => s.flags.includes('W'));
  const maxLoadAlign = loads.reduce((a, s) => Math.max(a, s.align), 0);

  if (maxLoadAlign < PAGE_16K) {
    findings.push({
      check: 'LOAD_ALIGN',
      detail: `max LOAD p_align 0x${maxLoadAlign.toString(16)} < 0x4000`,
    });
  }

  for (const seg of writableLoads) {
    if (seg.vaddr % PAGE_16K !== 0) {
      findings.push({
        check: 'LOAD_VADDR_ALIGN',
        detail: `writable LOAD vaddr 0x${seg.vaddr.toString(16)} not 16 KB aligned`,
      });
    }
    if (seg.offset % PAGE_16K !== 0) {
      findings.push({
        check: 'LOAD_OFFSET_ALIGN',
        detail: `writable LOAD offset 0x${seg.offset.toString(16)} not 16 KB aligned`,
      });
    }
  }

  // Official RELRO criteria (developer.android.com/guide/practices/page-sizes):
  // A shared object is 16 KB compliant with respect to RELRO if ANY of:
  //   (a) no GNU_RELRO segment exists;
  //   (b) (RELRO.VirtAddr + RELRO.MemSiz) % 0x4000 == 0;
  //   (c) GNU_RELRO occupies the entire remainder of its containing LOAD segment,
  //       i.e. LOAD.VirtAddr + LOAD.MemSiz == RELRO.VirtAddr + RELRO.MemSiz.
  let relroStatus = 'NO_RELRO_COMPLIANT';
  let relroCompliant = true;
  let relroDetail = 'no GNU_RELRO segment';

  if (relro) {
    const relroEnd = relro.vaddr + relro.memsz;
    const endAligned = relroEnd % PAGE_16K === 0;

    // The containing LOAD segment is the writable LOAD that starts at or before
    // RELRO.VirtAddr and whose range includes it. Fall back to the closest
    // preceding load when RELRO extends beyond the LOAD's memory size.
    const hostLoad = loads
      .filter((s) => s.flags.includes('W') && s.vaddr <= relro.vaddr)
      .sort((a, b) => b.vaddr - a.vaddr)[0];

    const loadEnd = hostLoad ? hostLoad.vaddr + hostLoad.memsz : null;
    const coversRemainder = hostLoad ? loadEnd === relroEnd : false;

    if (endAligned) {
      relroStatus = 'ALIGNED';
      relroCompliant = true;
      relroDetail = `(VirtAddr+MemSiz)=0x${relroEnd.toString(16)} % 0x4000 == 0`;
    } else if (coversRemainder) {
      relroStatus = 'COVERS_LOAD_REMAINDER';
      relroCompliant = true;
      relroDetail = `LOAD end == RELRO end (0x${relroEnd.toString(16)})`;
    } else {
      relroStatus = 'NOT_ALIGNED';
      relroCompliant = false;
      relroDetail = hostLoad
        ? `(VirtAddr+MemSiz)=0x${relroEnd.toString(16)} % 0x4000 != 0 and LOAD end 0x${loadEnd.toString(
            16
          )} != RELRO end; writable data follows RELRO in the same page`
        : `RELRO end 0x${relroEnd.toString(16)} not aligned and no containing writable LOAD found`;
      findings.push({ check: 'RELRO_ALIGN', detail: relroDetail });
    }

    if (hostLoad && relroEnd > loadEnd) {
      // RELRO.MemSiz larger than LOAD.MemSiz is how linkers pad RELRO up to the
      // page boundary. It is only a problem when criterion (b) fails, which the
      // NOT_ALIGNED branch above already reports.
      relroDetail += `; RELRO.MemSiz exceeds LOAD.MemSiz (linker padding)`;
    }
  }

  return {
    library: name,
    size: statSync(file).size,
    loadCount: loads.length,
    maxLoadAlign: `0x${maxLoadAlign.toString(16)}`,
    writableLoadCount: writableLoads.length,
    relroStatus,
    findingCount: findings.length,
    findings,
  };
}

const libDir = path.resolve(args.dir);
const readelf = path.resolve(args.readelf);
const files = readdirSync(libDir)
  .filter((f) => f.endsWith('.so'))
  .sort()
  .map((f) => path.join(libDir, f));

const results = [];
for (const f of files) {
  try {
    results.push(auditLibrary(readelf, f));
  } catch (err) {
    results.push({ library: path.basename(f), error: String(err && err.message ? err.message : err) });
  }
}

const nonCompliant = results.filter((r) => r.error || r.findingCount > 0);
const summary = {
  generatedAt: new Date().toISOString(),
  libraryDir: libDir,
  page_size_bytes: PAGE_16K,
  librariesAudited: results.length,
  nonCompliantCount: nonCompliant.length,
  relroStatusCounts: results.reduce((acc, r) => {
    const k = r.error ? 'ERROR' : r.relroStatus;
    acc[k] = (acc[k] || 0) + 1;
    return acc;
  }, {}),
  results,
};

const payload = { summary, libraries: results };

if (args.out) {
  writeFileSync(path.resolve(args.out), JSON.stringify(payload, null, 2) + '\n', 'utf8');
}

if (args.md) {
  const md = [];
  md.push('# ELF 16 KB page-size audit');
  md.push('');
  md.push(`Generated: ${summary.generatedAt}`);
  md.push(`Library directory: \`${summary.libraryDir}\``);
  md.push(`Page size assumed: ${PAGE_16K} bytes (16 KB)`);
  md.push('');
  md.push('## Summary');
  md.push('');
  md.push('| Metric | Value |');
  md.push('|---|---|');
  md.push(`| Libraries audited | ${summary.librariesAudited} |`);
  md.push(`| Libraries with any finding | ${summary.nonCompliantCount} |`);
  for (const [k, v] of Object.entries(summary.relroStatusCounts)) {
    md.push(`| RELRO status: ${k} | ${v} |`);
  }
  md.push('');
  md.push('RELRO compliance uses the official criteria: compliant when no `GNU_RELRO`');
  md.push('exists, when `(RELRO.VirtAddr + RELRO.MemSiz) % 0x4000 == 0`, or when');
  md.push('`LOAD.VirtAddr + LOAD.MemSiz == RELRO.VirtAddr + RELRO.MemSiz`.');
  md.push('');
  md.push('## Libraries with findings');
  md.push('');
  if (nonCompliant.length === 0) {
    md.push('None.');
  } else {
    md.push('| Library | RELRO status | Checks | Detail |');
    md.push('|---|---|---|---|');
    for (const r of nonCompliant) {
      if (r.error) {
        md.push(`| ${r.library} | ERROR | - | ${String(r.error).replace(/\|/g, '\\|')} |`);
        continue;
      }
      const checks = r.findings.map((f) => f.check).join(', ');
      const detail = r.findings.map((f) => f.detail).join('; ').replace(/\|/g, '\\|');
      md.push(`| ${r.library} | ${r.relroStatus} | ${checks} | ${detail} |`);
    }
  }
  writeFileSync(path.resolve(args.md), md.join('\n') + '\n', 'utf8');
}

console.log(
  JSON.stringify(
    {
      librariesAudited: summary.librariesAudited,
      nonCompliantCount: summary.nonCompliantCount,
      relroStatusCounts: summary.relroStatusCounts,
    },
    null,
    2
  )
);

for (const r of results) {
  if (r.error) {
    console.log(`ERROR ${r.library}: ${r.error}`);
    continue;
  }
  if (r.findingCount > 0) {
    console.log(`NONCOMPLIANT ${r.library} relro=${r.relroStatus} align=${r.maxLoadAlign}`);
    for (const f of r.findings) console.log(`    ${f.check}: ${f.detail}`);
  }
}
