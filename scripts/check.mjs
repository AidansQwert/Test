#!/usr/bin/env node
// Validates that the registry, the worker slug list and the public board agree.
// Run: node scripts/check.mjs   (exit 1 on any error)

import { readFile } from "node:fs/promises";

const errors = [];
const warns = [];

const worker = await readFile(new URL("../worker.js", import.meta.url), "utf8");
const registry = await readFile(new URL("../lib/registry.lua", import.meta.url), "utf8");
const page = await readFile(new URL("../index.html", import.meta.url), "utf8");

const slugBlock = worker.match(/const ICON_PID = \{([\s\S]*?)\};/);
if (!slugBlock) errors.push("worker.js: ICON_PID block not found");
const iconPids = new Set([...slugBlock[1].matchAll(/([a-z0-9_]+):\s*\d+/g)].map(m => m[1]));

const registryIds = [...registry.matchAll(/^\s*id = "([a-z0-9_]+)"/gm)].map(m => m[1]);
const boardIds = [...page.matchAll(/id:"([a-z0-9_]+)"/g)].map(m => m[1]);
const notes = (registry.match(/note = /g) || []).length;
const statuses = [...registry.matchAll(/status = "([^"]*)"/g)].map(m => m[1]);

const dupes = registryIds.filter((id, i) => registryIds.indexOf(id) !== i);
for (const id of new Set(dupes)) errors.push(`registry: duplicate module id "${id}"`);

for (const id of registryIds) {
  if (id !== "universal" && !iconPids.has(id)) {
    errors.push(`registry: "${id}" has no ICON_PID entry in worker.js (reports would 400)`);
  }
  if (!boardIds.includes(id)) {
    errors.push(`index.html: "${id}" is missing from the support board`);
  }
}

for (const id of iconPids) {
  if (!registryIds.includes(id)) warns.push(`worker.js: ICON_PID "${id}" has no registry module`);
}

for (const id of boardIds) {
  if (!registryIds.includes(id)) warns.push(`index.html: "${id}" is on the board but not in the registry`);
}

if (notes !== registryIds.length) {
  errors.push(`registry: ${registryIds.length} modules but ${notes} notes (every module needs one)`);
}

for (const s of statuses) {
  if (s !== "v" && s !== "b") errors.push(`registry: bad status "${s}" (only "v" or "b")`);
}
const featureRows = (registry.match(/^\s*[TSBDI]\("/gm) || []).length;
if (statuses.length !== featureRows) {
  errors.push(`registry: ${featureRows} feature constructors but ${statuses.length} statuses`);
}

if (!worker.includes('"report"')) warns.push("worker.js: no report bucket found");
if (!/severity/.test(worker)) errors.push("worker.js: report route does not read severity");
if (!/GAME_SLUGS/.test(worker)) errors.push("worker.js: GAME_SLUGS guard missing");

for (const w of warns) console.warn("warn  " + w);
for (const e of errors) console.error("error " + e);

console.log(`\n${registryIds.length} modules · ${featureRows} features · ${errors.length} errors · ${warns.length} warnings`);
process.exit(errors.length ? 1 : 0);
