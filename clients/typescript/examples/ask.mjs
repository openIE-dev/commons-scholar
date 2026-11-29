#!/usr/bin/env node
/**
 * Smoke example — requires `commons serve` on COMMONS_URL (default :8788).
 *
 *   node examples/ask.mjs "what increases motivation at work"
 */
import { CommonsClient } from "../dist/index.js";

const baseUrl = process.env.COMMONS_URL ?? "http://localhost:8788";
const q = process.argv.slice(2).join(" ") || "what increases motivation at work";
const commons = new CommonsClient({ baseUrl });

const stats = await commons.stats();
console.log(`commons @ ${baseUrl} — ${stats.ideas} ideas, smart=${stats.smart}`);

const res = await commons.ask(q, { top: 6 });
console.log(`[${res.mode} via ${res.mode_source}] ${res.query}`);
if (res.answer) console.log("\n" + res.answer + "\n");
for (const [i, h] of res.hits.entries()) {
  console.log(`[${i + 1}] ${h.statement}`);
  console.log(`    ${h.citation}`);
}
