# `commons-scholar` — Zero-Dependency TypeScript / JavaScript SDK (`v0.68.0`)

Universal TypeScript / ESM client for **The Commons** (`https://scholar.askdavidc.ai`) — runs identically in **Node 18+**, **Browsers**, **Deno**, **Bun**, and **Cloudflare Workers** using standard `globalThis.fetch`.

## Install (or Import Directly in Browser / Deno with Zero Build)

```bash
# npm / pnpm / bun via hosted npm registry (SHA-512 SRI verified):
npm install --registry https://scholar.askdavidc.ai/npm commons-scholar
```

```ts
// Or zero-install HTTPS ES Module (serves X-TypeScript-Types automatically):
import { CommonsClient } from "https://scholar.askdavidc.ai/esm/commons-scholar@0.68.0/index.js";
```

## Quickstart

```ts
import { CommonsClient } from "commons-scholar";

const scholar = new CommonsClient({ baseUrl: "https://scholar.askdavidc.ai" });

// 1. Streamed spoken-source search (merges SSE tokens + verbatim timestamped hits)
const res = await scholar.ask("reversible computing energy dissipation", { top: 5 });
for (const hit of res.hits) {
  console.log(hit.speaker, hit.citation, hit.quote);
}

// 2. Spoken prior art (earliest public disclosure) & contested claims
const prior = await scholar.priorArt("attention mechanism");
const opps = await scholar.opportunities("scaling laws");

// 3. 8-Ecosystem Channels, JouleDB Receipts, Sandboxed Capsules & truth.lock
const channels = await scholar.channels();
const receipt = await scholar.jouledbDistinction("Landauer limit", { top: 4 });
const caps = await scholar.capsules({ ecosystem: "science" });
const lock = await scholar.truthLockAudit("10.1147/rd.53.0183");

// 4. OpenAI /v1, A2A 1.0, ACP & Function-Calling Toolpacks
const tools = await scholar.toolpack("openai");
const chat = await scholar.chatCompletions("Audit Landauer limit at 300 K");
```

OpenAPI 3.1 specification: [`../../openapi/openapi.yaml`](../../openapi/openapi.yaml) (`https://scholar.askdavidc.ai/openapi.yaml`).
