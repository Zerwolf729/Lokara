#!/usr/bin/env node
// Extract marketplace feature evidence from local class indexes (09-evidence/class-index/*.txt).
// Prints counts grouped by namespace for chosen keyword groups. Writes a JSON summary to 09-evidence/class-index/feature-matches.json
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/class-index';
const refs = ['shopee-buyer', 'shopee-seller', 'tokopedia-buyer', 'tokopedia-seller'];

const groups = {
  cart: /cart/i,
  checkout: /checkout/i,
  order: /(^|\.)order/i,
  payment: /payment|checkout.*pay|pay.*checkout/i,
  wallet: /wallet|balance|topup|top_up/i,
  shipping: /shipping|shipment|logistic|delivery|courier/i,
  address: /address/i,
  wishlist: /wishlist|favorite/i,
  review: /review|rating/i,
  voucher: /voucher|coupon/i,
  promotion: /promotion|flashsale|flash_sale|campaign/i,
  search: /search/i,
  category: /category/i,
  product: /product/i,
  variant: /variant|sku/i,
  inventory: /inventory|stock/i,
  seller: /seller/i,
  store: /(^|\.)(shop|store|shopinfo|storeinfo)(\.|$)|ShopActivity|StoreActivity|ShopInfo|StoreInfo/i,
  refund: /refund|return.*order|order.*return/i,
  notification: /notification|noti\./i,
  chat: /chat/i,
  auth: /login|signup|register|auth/i,
  live: /live|livestream/i,
  analytics: /analytic|dashboard|revenue|statistic/i
};

const summary = {};
for (const ref of refs) {
  const p = path.join(base, ref + '.txt');
  if (!fs.existsSync(p)) { console.log('MISSING', ref); continue; }
  const lines = fs.readFileSync(p, 'utf8').split('\n').filter(Boolean);
  summary[ref] = { total: lines.length, groups: {} };
  for (const [g, re] of Object.entries(groups)) {
    const hits = lines.filter(l => re.test(l));
    summary[ref].groups[g] = { count: hits.length, sample: hits.slice(0, 12) };
  }
}

fs.writeFileSync(path.join(base, 'feature-matches.json'), JSON.stringify(summary, null, 1));

// concise table
const gnames = Object.keys(groups);
const hdr = ['group', ...refs.map(r => r.replace('-', '_'))].join('\t');
console.log(hdr);
for (const g of gnames) {
  const row = [g.padEnd(14)];
  for (const ref of refs) row.push(String(summary[ref]?.groups?.[g]?.count ?? '-').padStart(10));
  console.log(row.join('\t'));
}
console.log('\ntotals:', refs.map(r => `${r}=${summary[r]?.total}`).join(' '));
