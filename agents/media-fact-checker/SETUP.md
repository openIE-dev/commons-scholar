# Setup — Media Fact-Checker

This agent grounds every judgment in **The Commons MCP server** — either zero-install over HTTPS (`https://scholar.askdavidc.ai/mcp/core`, 8 focused spoken-evidence, spoken-prior-art, disagreement, and `truth.lock` tools) or 100% offline via a local `commons mcp --db <store>` binary.

## Option A: Zero-Install Remote MCP (Recommended)

[`mcp.json`](./mcp.json) is pre-configured to connect directly to `https://scholar.askdavidc.ai/mcp/core` (no API key or local build required):

```bash
claude mcp add --transport http scholar https://scholar.askdavidc.ai/mcp/core
```

## Option B: Offline Local `commons` Binary

Build it from the media-scholar Rust workspace (fast, no models needed for the MCP
server):

```bash
cd media-scholar/rust
cargo build -p commons-cli --release
# binary at target/release/commons — put it on your PATH
```

## 2. Get a commons store

Either import an existing Python-built `commons.db`, or ingest fresh media:

```bash
# migrate an existing commons.db → HyperDB
commons import /path/to/commons.db --out ~/commons_hdb

# …or ingest a live URL (needs --features candle build for extraction)
# commons ingest --db ~/commons_hdb "https://youtu.be/…"
```

Verify:

```bash
commons stats --db ~/commons_hdb
# media=…  ideas=…  entities=…  mentions=…
```

## 3. Point the agent at the store

- In [`mcp.json`](./mcp.json), set the `--db` arg to your store path
  (e.g. `~/commons_hdb`, absolute).
- In [`agent/instructions.md`](./agent/instructions.md), set `commons_db` in the
  `project-config` block to the same path.

## 4. Model (optional, for full sovereignty)

The agent is provider-agnostic (`agent/agent.ts`). To run **fully local**, point
your AI gateway at a llama.cpp/Ollama endpoint. For a 27B-class model that runs on
a laptop, serve **PrismML Ternary Bonsai 27B** — note it needs PrismML's llama.cpp
fork (its ternary kernels aren't in mainline):

```bash
git clone https://github.com/PrismML-Eng/llama.cpp && cd llama.cpp
cmake -B build && cmake --build build -j            # Metal by default on macOS
./build/bin/llama-server -m Ternary-Bonsai-27B-Q2_0.gguf --port 8080 -ngl 99
```

## 5. Try it

Ask the agent: *"Fact-check: financial rewards improve performance on creative
problem-solving."* It will call `commons_fact_check`, weigh independent
corroboration, and return a cited verdict.

You can also run the engine's built-in fact-checker directly, without the agent:

```bash
COMMONS_LLM_URL=http://localhost:8080 \
  commons fact-check --db ~/commons_hdb \
  "financial rewards improve performance on creative problem-solving"
```
