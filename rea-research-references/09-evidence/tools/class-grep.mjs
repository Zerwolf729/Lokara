#!/usr/bin/env node
// Grep class-index files with regex and print hits.
// Usage: node class-grep.mjs <ref> <regex> [limit]
import fs from 'node:fs';
import path from 'node:path';

const base = 'C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything/09-evidence/class-index';
const [ref, pattern, limitArg] = process.argv.slice(2);
if (!ref || !pattern) { console.error('usage: node class-grep.mjs <ref> <regex> [limit]'); process.exit(2); }
const limit = limitArg ? parseInt(limitArg, 10) : 100;
const file = path.join(base, ref + '.txt');
const lines = fs.readFileSync(file, 'utf8').split('\n').filter(Boolean);
const re = new RegExp(pattern, 'i');
const hits = lines.filter(l => re.test(l));
console.log(`# ${ref} /${pattern}/ -> ${hits.length} matches (showing ${Math.min(hits.length, limit)})`);
for (const h of hits.slice(0, limit)) console.log(h);
