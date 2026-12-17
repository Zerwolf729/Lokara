#!/usr/bin/env node
// List Activity classes matching commerce keywords per reference app.
// Usage: node activity-commerce.mjs <ref> [limit]
import fs from 'node:fs';
import path from 'node:path';

const [ref, limitArg] = process.argv.slice(2);
if (!ref) { console.error('usage: node activity-commerce.mjs <ref> [limit]'); process.exit(2); }
const limit = limitArg ? parseInt(limitArg, 10) : 200;
const lines = fs.readFileSync(path.join(process.cwd(), 'class-index', ref + '.txt'), 'utf8').split('\n').filter(Boolean);
const act = lines.filter(l => /Activity$/.test(l) && !l.includes('$'));
const kw = /(product|order|inventory|stock|ship|delivery|payout|store|seller|catalog|listing|fulfill|return|refund|chat|message|notif|setting|profile|account|live|video|campaign|voucher|promo|analytic|report|revenue|shop|price|sku|warehouse|warehouse|dispatch)/i;
const hits = act.filter(l => kw.test(l));
console.log(`# ${ref}: Activity classes=${act.length}, commerce-ish=${hits.length} (showing ${Math.min(hits.length, limit)})`);
for (const h of hits.slice(0, limit)) console.log(h);
