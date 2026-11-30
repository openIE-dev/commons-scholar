# Media Fact-Checker

> An [eve](https://vercel.com/eve) / [Atom Eve](https://www.atomeve.dev)–style agent that fact-checks claims against **grounded evidence from the commons** — every judgment cites a seekable locator in spoken or written source material, and weighs corroboration across *independent* sources.

Most agents ground on unverifiable text chunks. This one grounds on **the commons** — a provenance-first knowledge graph of human-shared ideas (spoken and written) where the unit of value is a *grounded idea* (the encoding unit): `{statement, speaker, exact quote, seekable locator, source, modality}`. Its trust signal isn't authority, it's **corroboration across independent sources**.

The agent is a thin wrapper: all knowledge comes from the **`commons` MCP server**, so the agent stays small and the sovereign Rust engine does the work — local-first, offline-capable, no data leaves your machine.

## What it does

Given a claim, it:
1. retrieves grounded evidence (real quotes + seekable citations),
2. counts how many **independent sources** (channel owners) assert or contradict it,
3. returns a one-word verdict (`Supported` / `Partially-supported` / `Contested` / `Unsupported` / `Insufficient-evidence`) with a short rationale citing the evidence `[n]` — **never asserting beyond it**.

Example verdict (real output):

> **Contested** — Evidence [2] directly shows financial rewards *worsened* performance on a creative problem-solving task (the candle problem), contradicting the claim. Other "rewards" hits are off-topic (ML reward functions, financial data), so the claim is contested by direct evidence.

## Tools (from the `commons` MCP server)

| Tool | Use |
|---|---|
| `commons_fact_check` | evidence for a claim + independent-source corroboration (`channel_owner`) |
| `commons_ask` | grounded ideas for a query, with citations |
| `commons_corroborated` | concepts asserted across ≥N independent sources |
| `commons_entity` | everything said about a concept, across sources |
| `commons_opportunities` | contested / emerging frontier concepts adjacent to a topic |
| `commons_get_idea` | one grounded idea — the encoding unit (statement, quote, seekable locator, modality) |
| `commons_living` | newest spoken/written ideas in the commons |
| `commons_stats` | size of the commons |
| `commons_gravity_channels` | 8-ecosystem channels, Danmaku Watch stage & Podcasting 2.0 feeds (on `/mcp`) |
| `commons_jouledb_morphic` | `10,240`-bit Amorphic VSA & signed Price-Per-Distinction receipts (on `/mcp`) |
| `commons_publish_deploy` | zero-password Ed25519 handle claim, capsule, disclosure & feed deploy (on `/mcp`) |

## Install

```bash
npx atom-eve add media-fact-checker
```

Then follow [`SETUP.md`](./SETUP.md) to point it at a commons store.

## Why this is different

- **Real citations, not vibes** — every claim links to a seekable locator (e.g. `youtube.com/watch?v=…&t=271s` or a document page), verifiable in one click.
- **Corroboration as trust** — agreement across *independent channel owners* matters more than one loud source (structural, anti-poisoning). Spoken and written can corroborate in the same graph.
- **Sovereign** — the commons is a local Rust engine; the agent calls it over MCP. Works fully offline.
