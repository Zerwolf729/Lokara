// Summarize one REA inspect-android-package Evidence JSON file.
// Usage: node summarize-android-package.mjs <absolute-json-path>
import fs from 'node:fs';
import path from 'node:path';

const file = process.argv[2];
const raw = fs.readFileSync(file, 'utf8').replace(/^﻿/, '');
const d = JSON.parse(raw);
const r = d.normalized_result || d.result;
const comps = (r.components && r.components.items) || [];
const kinds = {};
for (const c of comps) kinds[c.kind] = (kinds[c.kind] || 0) + 1;

const launcher = comps.filter(c => (c.actions || []).includes('android.intent.action.MAIN') && (c.categories || []).includes('android.intent.category.LAUNCHER'));
const exported = comps.filter(c => c.exported === true);
const deepLinks = comps.filter(c => (c.intent_filters || []).some(f => (f.data || []).some(dd => dd.scheme || dd.host)));

console.log(`FILE: ${path.basename(path.dirname(file))}`);
console.log(`package=${r.package_name} version=${r.version_name} (${r.version_code}) minSdk=${r.min_sdk} targetSdk=${r.target_sdk}`);
console.log(`classes=${r.class_count} resources=${r.resource_count} perms=${r.permissions.length}`);
console.log(`components=${comps.length} kinds=${JSON.stringify(kinds)} status=${r.components.status} exported=${exported.length}`);
console.log(`launcher=${launcher.map(c=>c.name).join(',')}`);
console.log(`deeplink_activities=${deepLinks.length}`);

// collect interesting activity names for marketplace research
const kw = /(home|search|product|cart|checkout|order|payment|ship|address|wallet|wishlist|review|profile|setting|login|signin|register|auth|chat|notif|promo|voucher|flash|category|seller|store|inventory|stock|variant|refund|return|complaint|report|analytic|revenue|balance|top.?up|delivery|track)/i;
const hits = comps.filter(c => c.kind === 'activity' && kw.test(c.name || '')).map(c => c.name);
console.log(`activity_keyword_hits=${hits.length}`);
for (const h of hits.slice(0, 200)) console.log('  ' + h);

console.log('permissions:');
for (const p of r.permissions) console.log('  ' + p);
console.log(`limitations=${JSON.stringify(d.limitations || r.limitations)}`);
console.log(`evidence_id=${d.evidence_id}`);
