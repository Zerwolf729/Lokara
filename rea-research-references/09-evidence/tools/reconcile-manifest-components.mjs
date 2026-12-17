// reconcile-manifest-components.mjs
// Purpose: build a split-aware Android component inventory that fuses every
//          decoded split manifest for one application, preserving the source
//          split for every declaration. This addresses ISS-004, where REA's
//          base-only inspection returned a capacity-truncated component array.
//
// Input (read-only):   00-reference-apks/<ref>/decoded/<split>/AndroidManifest.xml
// Output (new files):  09-evidence/class-index/manifest-reconcile-<ref>.txt
//                      09-evidence/class-index/manifest-reconcile-<ref>.json
//
// Usage:
//   node reconcile-manifest-components.mjs [--ref shopee-buyer]
//
// Notes:
//   - Never writes into 00-reference-apks/**. Manifests are only read.
//   - Counts are exact per split. The fused count is the union of fully
//     qualified component names; a name declared in two splits is counted once
//     in the union and recorded separately as a duplicate declaration.
//   - A manifest that fails to parse is reported, not silently skipped.

import fs from 'fs';
import path from 'path';

const root = process.cwd();
const refs = [
  'shopee-buyer',
  'shopee-seller',
  'tokopedia-buyer',
  'tokopedia-seller',
];

const KINDS = ['activity', 'activity-alias', 'service', 'receiver', 'provider'];

const args = process.argv.slice(2);
const refArgIndex = args.indexOf('--ref');
const selectedRefs =
  refArgIndex >= 0 && args[refArgIndex + 1] ? [args[refArgIndex + 1]] : refs;

// ---------------------------------------------------------------------------
// Minimal XML scanning
//
// Apktool writes a plain-text AndroidManifest.xml. A hand-rolled scanner is
// used instead of a full DOM parser because the manifests are large (Shopee
// Buyer exceeds 10k lines) and only element start tags with their attributes
// matter here. Every start tag is captured with its source line number.
// ---------------------------------------------------------------------------

function attr(tagText, name) {
  // Prefer the un-namespaced form used by AAPT ("android:name") then fall back
  // to a bare name. Attribute values are always double quoted in Apktool output.
  const patterns = [
    new RegExp(`android:${name}\\s*=\\s*"([^"]*)"`),
    new RegExp(`\\b${name}\\s*=\\s*"([^"]*)"`),
  ];
  for (const re of patterns) {
    const m = tagText.match(re);
    if (m) return m[1];
  }
  return null;
}

// Collects direct <application> children so that activity declarations nested
// inside <activity-alias> or <provider> metadata are not double counted.
// The <queries> subtree (package-visibility provider entries) is NOT a component
// declaration and is excluded from counts.
function scanManifest(text, splitName) {
  const components = Object.fromEntries(KINDS.map((k) => [k, []]));
  const problems = [];

  const lines = text.split(/\r?\n/);
  const stack = [];
  const results = [];

  lines.forEach((line, idx) => {
    const lineNo = idx + 1;
    // Ignore comments outright so their content cannot create false matches.
    const stripped = line.replace(/<!--[\s\S]*?-->/g, '');

    const closeMatch = stripped.match(/<\/([A-Za-z0-9_:.-]+)\s*>/);
    if (closeMatch) {
      const tag = closeMatch[1];
      for (let i = stack.length - 1; i >= 0; i--) {
        if (stack[i].tag === tag) {
          stack.length = i;
          break;
        }
      }
      return;
    }

    const selfClosing = /\/>\s*$/.test(stripped);
    const openMatch = stripped.match(/<([A-Za-z0-9_:.-]+)((?:[^>"]|"[^"]*")*?)>/);
    if (!openMatch) return;

    const tag = openMatch[1];
    const tagText = stripped;

    if (tag === 'application') {
      stack.push({ tag, lineNo });
      return;
    }

    if (tag === 'queries') {
      // Everything inside <queries> is a package-visibility declaration, not an
      // in-app component. Track depth so we can re-engage at </queries>.
      stack.push({ tag, lineNo, isQueries: true });
      return;
    }

    const insideQueries = stack.some((f) => f.isQueries);

    if (KINDS.includes(tag) && !insideQueries) {
      const parent = stack[stack.length - 1];
      const isDirectApplicationChild = parent && parent.tag === 'application';

      if (!isDirectApplicationChild) {
        problems.push(
          `${splitName}:${lineNo}: <${tag}> not a direct <application> child (parent=${
            parent ? parent.tag : 'none'
          }); recorded with parent context`
        );
      }

      const name = attr(tagText, 'name');
      if (!name) {
        problems.push(`${splitName}:${lineNo}: <${tag}> without android:name`);
      } else {
        components[tag].push({
          kind: tag,
          name,
          split: splitName,
          line: lineNo,
          exported: attr(tagText, 'exported'),
          permission: attr(tagText, 'permission'),
          process: attr(tagText, 'process'),
          directApplicationChild: Boolean(isDirectApplicationChild),
        });
      }

      if (!selfClosing) stack.push({ tag, lineNo });
      return;
    }

    if (!selfClosing) stack.push({ tag, lineNo });
  });

  return { components, problems };
}

function listDecodedSplits(ref) {
  const dir = path.join(root, '00-reference-apks', ref, 'decoded');
  if (!fs.existsSync(dir)) return [];
  return fs
    .readdirSync(dir, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name)
    .filter((name) => fs.existsSync(path.join(dir, name, 'AndroidManifest.xml')))
    .sort();
}

function reconcile(ref) {
  const splitNames = listDecodedSplits(ref);
  if (splitNames.length === 0) {
    return { ref, error: 'no decoded splits with AndroidManifest.xml found' };
  }

  const perSplit = [];
  const fused = Object.fromEntries(KINDS.map((k) => [k, new Map()]));
  const allProblems = [];
  let packageName = null;

  for (const split of splitNames) {
    const manifestPath = path.join(
      root,
      '00-reference-apks',
      ref,
      'decoded',
      split,
      'AndroidManifest.xml'
    );
    let text;
    try {
      text = fs.readFileSync(manifestPath, 'utf8');
    } catch (err) {
      allProblems.push(`${split}: failed to read manifest: ${err.message}`);
      continue;
    }

    if (!packageName) {
      const pkg = text.match(/package\s*=\s*"([^"]+)"/);
      if (pkg) packageName = pkg[1];
    }

    const { components, problems } = scanManifest(text, split);
    allProblems.push(...problems);

    const splitCounts = {};
    for (const kind of KINDS) {
      splitCounts[kind] = components[kind].length;
      for (const c of components[kind]) {
        const existing = fused[kind].get(c.name);
        if (existing) {
          existing.declaredIn.push(split);
          existing.records.push(c);
        } else {
          fused[kind].set(c.name, {
            name: c.name,
            kind,
            declaredIn: [split],
            records: [c],
          });
        }
      }
    }

    perSplit.push({ split, counts: splitCounts, bytes: text.length });
  }

  const unionCounts = {};
  const duplicateCounts = {};
  for (const kind of KINDS) {
    unionCounts[kind] = fused[kind].size;
    duplicateCounts[kind] = [...fused[kind].values()].filter((v) => v.declaredIn.length > 1).length;
  }

  return {
    ref,
    packageName,
    splitCount: perSplit.length,
    perSplit,
    unionCounts,
    duplicateCounts,
    problems: allProblems,
    fused: Object.fromEntries(
      KINDS.map((k) => [k, [...fused[k].values()].sort((a, b) => a.name.localeCompare(b.name))])
    ),
  };
}

function renderReport(result) {
  const L = [];
  L.push(`# AndroidManifest component reconciliation — ${result.ref}`);
  L.push('');
  L.push(`Generated: ${new Date().toISOString()}`);
  L.push(`Package: ${result.packageName || 'UNKNOWN'}`);
  L.push(`Generator: 09-evidence/tools/reconcile-manifest-components.mjs`);
  L.push('');
  L.push('Scope: every decoded split manifest under `00-reference-apks/' + result.ref + '/decoded/*/AndroidManifest.xml`.');
  L.push('This fuses base and configuration/dynamic-feature manifests, which the earlier');
  L.push('base-only extraction did not do. Split provenance is retained for every component.');
  L.push('');

  L.push('## Per-split counts');
  L.push('');
  L.push('| Split | activity | activity-alias | service | receiver | provider | manifest bytes |');
  L.push('|---|---:|---:|---:|---:|---:|---:|');
  for (const s of result.perSplit) {
    L.push(
      `| ${s.split} | ${s.counts.activity} | ${s.counts['activity-alias']} | ${s.counts.service} | ${s.counts.receiver} | ${s.counts.provider} | ${s.bytes} |`
    );
  }
  L.push('');

  L.push('## Fused union counts');
  L.push('');
  L.push('| Kind | Union (unique names) | Names declared in more than one split |');
  L.push('|---|---:|---:|');
  for (const k of KINDS) {
    L.push(`| ${k} | ${result.unionCounts[k]} | ${result.duplicateCounts[k]} |`);
  }
  L.push('');

  const totalUnion = KINDS.reduce((a, k) => a + result.unionCounts[k], 0);
  L.push(`Total fused component declarations (unique): ${totalUnion}`);
  L.push('');

  if (result.problems.length) {
    L.push('## Parser notes');
    L.push('');
    for (const p of result.problems.slice(0, 200)) L.push(`- ${p}`);
    if (result.problems.length > 200) {
      L.push(`- ... ${result.problems.length - 200} more`);
    }
    L.push('');
  }

  L.push('## Cross-split duplicates');
  L.push('');
  let anyDup = false;
  for (const k of KINDS) {
    for (const entry of result.fused[k]) {
      if (entry.declaredIn.length > 1) {
        anyDup = true;
        L.push(`- ${k} \`${entry.name}\` — declared in: ${entry.declaredIn.join(', ')}`);
      }
    }
  }
  if (!anyDup) L.push('None.');
  L.push('');

  L.push('## All components by split');
  L.push('');
  for (const s of result.perSplit) {
    L.push(`### ${s.split}`);
    L.push('');
    for (const k of KINDS) {
      if (s.counts[k] === 0) continue;
      L.push(`**${k}** (${s.counts[k]})`);
      L.push('');
      for (const entry of result.fused[k]) {
        if (!entry.declaredIn.includes(s.split)) continue;
        const rec = entry.records.find((r) => r.split === s.split);
        const flags = [];
        if (rec.exported === 'true') flags.push('exported');
        if (rec.permission) flags.push(`permission=${rec.permission}`);
        if (rec.process) flags.push(`process=${rec.process}`);
        if (rec.directApplicationChild === false) flags.push('nested');
        L.push(`- \`${entry.name}\`${flags.length ? ' — ' + flags.join(', ') : ''}`);
      }
      L.push('');
    }
  }

  return L.join('\n') + '\n';
}

const summaryLines = [];
for (const ref of selectedRefs) {
  const result = reconcile(ref);
  const outBase = path.join(root, '09-evidence', 'class-index', `manifest-reconcile-${ref}`);
  if (result.error) {
    summaryLines.push(`${ref}: ERROR ${result.error}`);
    continue;
  }
  fs.writeFileSync(`${outBase}.json`, JSON.stringify(result, null, 2) + '\n', 'utf8');
  fs.writeFileSync(`${outBase}.txt`, renderReport(result), 'utf8');
  const totalUnion = KINDS.reduce((a, k) => a + result.unionCounts[k], 0);
  summaryLines.push(
    `${ref}: splits=${result.splitCount} union_total=${totalUnion} ` +
      KINDS.map((k) => `${k}=${result.unionCounts[k]}`).join(' ') +
      ` problems=${result.problems.length}`
  );
}

fs.writeFileSync(
  path.join(root, '09-evidence', 'class-index', 'manifest-reconcile-summary.txt'),
  summaryLines.join('\n') + '\n',
  'utf8'
);

console.log(summaryLines.join('\n'));
