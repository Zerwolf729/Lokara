// extract-manifest-components.mjs
// Purpose: parse the decoded AndroidManifest.xml text stored by REA in
//          09-evidence/raw/<ref>/android-package.json (normalized_result.manifest.text)
//          and write per-reference component inventories.
//
// Input (read-only):   09-evidence/raw/<ref>/android-package.json
// Output (new files):  09-evidence/class-index/manifest-components-<ref>.txt
//
// Usage:
//   node 09-evidence/tools/extract-manifest-components.mjs
//
// Notes:
//   - Never writes into 00-reference-apks/**. The APK is not touched.
//   - Counts are exact for the base APK manifest only. Split APKs have their own manifests.

import fs from 'fs';
import path from 'path';

const root = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything';
const refs = ['shopee-buyer', 'shopee-seller', 'tokopedia-buyer', 'tokopedia-seller'];

const KINDS = ['activity', 'activity-alias', 'service', 'receiver', 'provider'];

function readManifest(ref) {
  const p = path.join(root, '09-evidence/raw', ref, 'android-package.json');
  const raw = fs.readFileSync(p, 'utf8').replace(/^\uFEFF/, '');
  const j = JSON.parse(raw);
  return {
    json: j,
    text: j.normalized_result.manifest.text,
    packageName: j.normalized_result.package_name,
    versionName: j.normalized_result.version_name,
  };
}

function attr(attrs, name) {
  const m = new RegExp('android:' + name + '="([^"]*)"').exec(attrs);
  return m ? m[1] : null;
}

function collectComponents(text) {
  const result = {};
  for (const kind of KINDS) {
    // Match only the exact element name: <activity ...> must not match <activity-alias ...>
    const re = new RegExp('<' + kind + '(?=[\\s/>])([^>]*)>', 'g');
    const list = [];
    let m;
    while ((m = re.exec(text))) {
      const attrs = m[1];
      const name = attr(attrs, 'name');
      if (!name) continue;
      list.push({
        name,
        targetActivity: attr(attrs, 'targetActivity'),
        exported: attr(attrs, 'exported'),
        permission: attr(attrs, 'permission'),
        process: attr(attrs, 'process'),
        enabled: attr(attrs, 'enabled'),
      });
    }
    result[kind] = list;
  }
  return result;
}

function collectUnique(text, pattern) {
  const out = new Set();
  const re = new RegExp(pattern, 'g');
  let m;
  while ((m = re.exec(text))) out.add(m[1]);
  return [...out].sort();
}

function collectIntentFilters(text) {
  // Restrict to <intent-filter> blocks so <data> inside <queries> is not mixed in.
  const blocks = [];
  const re = /<intent-filter[\s\S]*?<\/intent-filter>/g;
  let m;
  while ((m = re.exec(text))) blocks.push(m[0]);
  const joined = blocks.join('\n');
  return {
    filterCount: blocks.length,
    schemes: collectUnique(joined, 'android:scheme="([^"]+)"'),
    hosts: collectUnique(joined, 'android:host="([^"]+)"'),
    paths: collectUnique(joined, 'android:pathPrefix="([^"]+)"'),
    exactPaths: collectUnique(joined, 'android:path="([^"]+)"'),
    actions: collectUnique(joined, 'android:name="(android\\.intent\\.action\\.[^"]+)"'),
  };
}

function collectLaunchers(text) {
  // Activities whose intent filter contains MAIN + LAUNCHER
  // Also treat <activity-alias> with a MAIN+LAUNCHER filter as a launcher.
  const out = [];
  const re = /<(activity|activity-alias)\b([^>]*)>([\s\S]*?)<\/\1>/g;
  let m;
  while ((m = re.exec(text))) {
    const attrs = m[2];
    const body = m[3];
    if (/android\.intent\.action\.MAIN/.test(body) && /android\.intent\.category\.LAUNCHER/.test(body)) {
      const name = attr(attrs, 'name');
      if (name) out.push(name);
    }
  }
  return out;
}

function collectApplication(text) {
  const m = /<application\b([^>]*)>/.exec(text);
  if (!m) return null;
  const a = m[1];
  return {
    name: attr(a, 'name'),
    theme: attr(a, 'theme'),
    label: attr(a, 'label'),
    networkSecurityConfig: attr(a, 'networkSecurityConfig'),
    allowBackup: attr(a, 'allowBackup'),
    usesCleartextTraffic: attr(a, 'usesCleartextTraffic'),
    largeHeap: attr(a, 'largeHeap'),
    extractNativeLibs: attr(a, 'extractNativeLibs'),
    appComponentFactory: attr(a, 'appComponentFactory'),
    requestLegacyExternalStorage: attr(a, 'requestLegacyExternalStorage'),
  };
}

function collectPermissions(text) {
  return {
    usesPermission: collectUnique(text, '<uses-permission[^>]*android:name="([^"]+)"'),
    declaredPermission: collectUnique(text, '<permission[^>]*android:name="([^"]+)"'),
    features: collectUnique(text, '<uses-feature[^>]*android:name="([^"]+)"'),
    queriesPackages: collectUnique(text, '<package[^>]*android:name="([^"]+)"'),
  };
}

for (const ref of refs) {
  const { text, packageName, versionName } = readManifest(ref);
  const components = collectComponents(text);
  const filters = collectIntentFilters(text);
  const app = collectApplication(text);
  const perms = collectPermissions(text);
  const launchers = collectLaunchers(text);
  const aliases = components['activity-alias'].length;

  const lines = [];
  lines.push('# AndroidManifest component inventory — ' + ref);
  lines.push('# Generated: ' + new Date().toISOString());
  lines.push('# Source: 09-evidence/raw/' + ref + '/android-package.json');
  lines.push('# Generator: 09-evidence/tools/extract-manifest-components.mjs');
  lines.push('# Package: ' + packageName + ' ' + versionName);
  lines.push('# Scope: base APK manifest only; split APKs carry separate manifests.');
  lines.push('');
  lines.push('## Counts');
  for (const kind of KINDS) lines.push(kind + '_total=' + components[kind].length);
  for (const kind of KINDS) {
    lines.push(kind + '_exported=' + components[kind].filter((c) => c.exported === 'true').length);
  }
  lines.push('activity_including_alias=' + (components.activity.length + components['activity-alias'].length));
  lines.push('intent_filter_blocks=' + filters.filterCount);
  lines.push('');
  lines.push('## Application');
  if (app) {
    for (const k of Object.keys(app)) if (app[k] !== null) lines.push('application.' + k + '=' + app[k]);
  }
  lines.push('');
  lines.push('## Launcher activities (MAIN + LAUNCHER)');
  for (const l of launchers) lines.push('LAUNCHER ' + l);
  lines.push('');
  lines.push('## Exported components');
  for (const kind of KINDS) {
    for (const c of components[kind]) {
      if (c.exported === 'true') {
        lines.push(kind.toUpperCase() + ' ' + c.name + (c.permission ? ' permission=' + c.permission : ''));
      }
    }
  }
  lines.push('');
  lines.push('## Activity-alias entries');
  for (const c of components['activity-alias']) {
    lines.push(
      'ALIAS ' + c.name + ' target=' + (c.targetActivity || '?') + ' exported=' + (c.exported || 'unspecified')
    );
  }
  lines.push('');
  lines.push('## All components');
  for (const kind of KINDS) {
    for (const c of components[kind]) {
      lines.push(kind.toUpperCase() + ' ' + c.name + ' exported=' + (c.exported || 'unspecified'));
    }
  }
  lines.push('');
  lines.push('## Intent filter schemes');
  for (const s of filters.schemes) lines.push('SCHEME ' + s);
  lines.push('');
  lines.push('## Intent filter hosts');
  for (const h of filters.hosts) lines.push('HOST ' + h);
  lines.push('');
  lines.push('## Intent filter path prefixes');
  for (const p of filters.paths) lines.push('PATH ' + p);
  lines.push('');
  lines.push('## Intent filter exact paths');
  for (const p of filters.exactPaths) lines.push('PATH_EXACT ' + p);
  lines.push('');
  lines.push('## Intent filter actions');
  for (const a of filters.actions) lines.push('ACTION ' + a);
  lines.push('');
  lines.push('## Permissions');
  for (const p of perms.usesPermission) lines.push('USES_PERMISSION ' + p);
  lines.push('');
  lines.push('## Declared permissions');
  for (const p of perms.declaredPermission) lines.push('DECLARED_PERMISSION ' + p);
  lines.push('');
  lines.push('## Required hardware features');
  for (const f of perms.features) lines.push('USES_FEATURE ' + f);
  lines.push('');
  lines.push('## Queried packages (<queries><package>)');
  for (const q of perms.queriesPackages) lines.push('QUERIED_PACKAGE ' + q);

  const outPath = path.join(root, '09-evidence/class-index', 'manifest-components-' + ref + '.txt');
  fs.writeFileSync(outPath, lines.join('\n') + '\n', 'utf8');
  console.log(
    ref +
      ' -> ' + outPath +
      ' | activities=' + components.activity.length +
      ' exported=' + components.activity.filter((c) => c.exported === 'true').length +
      ' services=' + components.service.length +
      ' receivers=' + components.receiver.length +
      ' providers=' + components.provider.length +
      ' schemes=' + filters.schemes.length
  );
}
