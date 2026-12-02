# ai-sdk-commons

A [Vercel AI SDK](https://ai-sdk.dev) chat app that answers **grounded in The Commons** (`https://scholar.askdavidc.ai`) — retrieving timestamped spoken quotes, independent channel-owner corroboration, and contested claims via the unified [`commons-scholar`](../../clients/typescript) (`v0.63.0`) SDK.

```
Browser (useChat)
   │  streamText
app/api/chat/route.ts ──tools: search / idea / living / …──▶ commons-scholar ──▶ scholar.askdavidc.ai (or local commons serve)
   │  provider-agnostic
OpenAI-compatible LLM (https://scholar.askdavidc.ai/v1, llama.cpp, Ollama, or OpenAI)
```

## Run

1. Point `COMMONS_SERVE` at `https://scholar.askdavidc.ai` (the zero-setup default) or run a local `commons serve --db ~/commons_hdb --port 8788`.
2. Install `commons-scholar` (from the hosted registry `https://scholar.askdavidc.ai/npm` or local workspace path) and start the app:
   ```bash
   npm install
   npm run verify     # headless check: agent tool-calls The Commons and prints a timestamped cited answer
   npm run dev        # streaming chat UI at http://localhost:3000
   ```

## Tools

| Tool | HTTP | Use |
| :--- | :--- | :--- |
| `search_commons` | `/api/ask/stream` | Spoken & written claims with verbatim quotes, playable timestamps, and `independent_sources` |
| `list_corroborated` | `/api/corroborated` | Concepts corroborated across independent channel owners |
| `browse_entity` | `/api/entity` | All timestamped moments for one concept |
| `list_opportunities` | `/api/opportunities` | Cross-speaker disagreements & emerging angles |
| `get_idea` | `/api/idea` | Single claim record with quote and seekable URL |
| `list_living` | `/api/living` | Newest ingested spoken and written claims |

Also compatible with all `v73` `CommonsClient` ecosystem methods (`channels`, `watch`, `jouledbDistinction`, `distinctionReceipt`, `capsules`, `identity`, `publishCapsule`, `publishDisclosure`, `truthLockAudit`).
