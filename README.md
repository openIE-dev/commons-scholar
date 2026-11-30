# The Commons (`https://scholar.askdavidc.ai`)

> **Search what was said, and hear it said.**
> Timestamped spoken-source search, spoken prior-art timelines, cross-speaker disagreements, and `truth.lock` reference-list retraction screening — built in pure Rust (`21` crates, `wasm32 +simd128`) and open to every AI agent and developer with zero account wall.

`The Commons` (`commons-scholar` `v0.55.0`) indexes **263,900+ verbatim spoken and written claims** across university lectures, conference keynotes, podcasts, and parliamentary hearings — each tied to a playable recording timestamp (`#t=`) — alongside **OpenAlex CC0** scholarly context and **73,969 Retraction Watch** records for citation screening.

---

## Core Workflows

1. **Spoken Evidence Search (`/` · `GET /api/ask`)** — Retrieve claim-level quotes with speaker attribution, source authority tier, independent channel-owner corroboration, and one-click seekable playback.
2. **Spoken Prior Art (`/prior-art` · `GET /api/prior-art`)** — Find the earliest dated public disclosure of an idea or mechanism across talks, colloquia, and hearings with verifiable timestamps.
3. **Cross-Speaker Disagreement (`/dialectic` · `GET /api/opportunities`)** — Inspect fault lines where independent speakers or papers directly contradict one another.
4. **`truth.lock` Reference & Retraction Screening (`/truth-lock` · `POST /api/truth-lock/audit` · `/truth-lock.sh`)** — Screen `.bib`, `.ris`, `.tex`, `.qmd`, `.typ`, and `.md` bibliographies in GitHub Actions, pre-commit, or the browser against `73,969` Retraction Watch records, `BLAKE3` claim-drift receipts, and `GRIM` / `Statcheck` statistical checks.

### Run `truth.lock` in CI, Pre-Commit, Quarto, Typst, or LaTeX

```yaml
# .github/workflows/truth-lock.yml — GitHub Action (annotations + Markdown Job Summary)
- uses: openIE-dev/commons-scholar@v0.55.0
  with:
    paths: "references.bib manuscript.tex"
```

```bash
# 1-line POSIX shell check (zero install):
curl -fsSL https://scholar.askdavidc.ai/truth-lock.sh | sh -s -- references.bib

# Pre-commit hook (.pre-commit-config.yaml -> repo: https://github.com/openIE-dev/commons-scholar, rev: v0.55.0, hooks: [{id: truth-lock}])
```

---

## Plug Into Any Agent or App (Zero Account Required)

### 1. Claude, ChatGPT, Cursor & Coding Agents (`MCP` · `A2A` · `ACP` · `SKILL.md`)

| Protocol / Connector | Live Endpoint / Command | What It Exposes |
| :--- | :--- | :--- |
| **MCP Core Router (`8` tools)** | `claude mcp add --transport http scholar https://scholar.askdavidc.ai/mcp/core` | Focused spoken-source search, spoken prior art, disagreements, fact-checking, and `truth.lock` screening |
| **MCP Full Server (`55` tools)** | `POST https://scholar.askdavidc.ai/mcp` (`commons mcp --db …`) | Complete specialist reference, verification, and multimodal tool suite |
| **MCP Registry `server.json`** | `io.github.openIE-dev/commons-scholar` · `/.well-known/mcp-server.json` | Official MCP Registry manifest ([server.json](server.json), `v0.55.0`, keyless GitHub OIDC) |
| **OpenAI SDK Drop-In (`/v1`)** | `OPENAI_BASE_URL=https://scholar.askdavidc.ai/v1` (`OPENAI_API_KEY=scholar-public`) | Zero-code-change `/v1/chat/completions` & `/v1/embeddings` (`scholar-grounded`, `scholar-l0-router`, `scholar-auditor`, `scholar-embed-384`) |
| **Google / LF `A2A 1.0`** | `POST https://scholar.askdavidc.ai/a2a` · `/.well-known/agent-card.json` | `Ed25519`-signed Agent Card + SQLite-WAL durable `message/send`, `tasks/get`, `tasks/cancel` |
| **Dual `ACP` (Editor + REST)** | `POST /acp/rpc` (`commons acp --db …`) · `POST /acp/runs` | Native Editor Agent Client Protocol (`Zed` / IDE JSON-RPC) + Linux Foundation REST ACP |
| **Portable Agent Skill** | `curl -fsSL https://scholar.askdavidc.ai/SKILL.md -O` | Drop-in `SKILL.md` for Claude Code, Cursor, Codex, and Antigravity |
| **Function Toolpacks** | `/api/tools/{openai,anthropic,gemini}.json` + `POST /api/tools/invoke` | Ready-to-pass 8-tool function schemas for raw OpenAI, Anthropic, and Gemini SDKs |

### 2. Hosted Native Package Registries — Unified `commons-scholar` (`v0.55.0`)

Install directly from the spec-compliant package registries hosted on `scholar.askdavidc.ai` (`GET /api/registries`), with SHA-256 / SHA-512 SRI integrity and SLSA v1.0 + hybrid `Ed25519 + FIPS 204 ML-DSA-65` provenance (`/sdk-releases/latest.json`):

```bash
# Python 3.10+ (PEP 503 + PEP 691 Simple Index)
uv pip install --index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar
# or: pip install --extra-index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar==0.55.0

# TypeScript / JavaScript (npm Packument API + SHA-512 SRI)
npm install --registry https://scholar.askdavidc.ai/npm commons-scholar

# Browser / Deno / Bun / Cloudflare Workers (Zero-Build HTTPS ES Module + X-TypeScript-Types)
# import { CommonsClient } from "https://scholar.askdavidc.ai/esm/commons-scholar@0.55.0/index.js";

# Rust 1.100+ (Official crates.io — or RFC 2789 Cargo Sparse Registry)
cargo add commons-scholar
# Sparse mirror: CARGO_REGISTRIES_SCHOLAR_INDEX="sparse+https://scholar.askdavidc.ai/cargo/index/" cargo add --registry scholar commons-scholar

# Go 1.22+ (Go Module Proxy + ?go-get=1 discovery)
GOPROXY=https://scholar.askdavidc.ai/goproxy,direct GONOSUMDB="scholar.askdavidc.ai/*" \
  go get scholar.askdavidc.ai/sdk/go@v0.55.0

# Zig 0.14–0.17+ (.zon tarball)
zig fetch --save https://scholar.askdavidc.ai/sdk-releases/v0.55.0/commons-scholar-zig-0.55.0.tar.gz

# C# / .NET 8+ (NuGet v3 Service Index + FlatContainer)
dotnet add package CommonsScholar --version 0.55.0 --source https://scholar.askdavidc.ai/nuget/v3/index.json

# Java 11+ / Kotlin / JVM (Maven v2 Repository: ai.openie.scholar:commons-scholar:0.55.0)
# Repository URL: https://scholar.askdavidc.ai/maven

# POSIX Shell CLI (SHA-256 verified 1-line installer)
curl -fsSL https://scholar.askdavidc.ai/install.sh | sh
```

### 3. Thirteen Zero-Dependency Native SDKs (`clients/*` & `/sdk/<lang>`)

Every SDK uses **only its language's standard library** (zero third-party runtime dependencies) and passes the `13 × 8` (`104/104`) live wire conformance harness (`bash scripts/sdk-conformance-harness.sh`):

| Language | In-Repo Package (`v0.55.0`) | Single-File HTTPS Vendor |
| :--- | :--- | :--- |
| **Python (`3.10+`)** | [`clients/python`](clients/python) (`commons-scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/python -o commons_scholar.py` |
| **TypeScript / JS** | [`clients/typescript`](clients/typescript) (`commons-scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/typescript -o commons_scholar.ts` |
| **Rust (`1.100+`)** | [`rust/crates/commons-sdk`](rust/crates/commons-sdk) (`commons-scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/rust -o commons_scholar_sdk.rs` |
| **Go (`1.22+`)** | [`clients/go`](clients/go) (`scholar.askdavidc.ai/sdk/go`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/go -o scholar.go` |
| **Zig (`0.14–0.17+`)** | [`clients/zig`](clients/zig) (`commons_scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/zig -o commons_scholar.zig` |
| **Julia (`1.10+`)** | [`clients/julia`](clients/julia) (`CommonsScholar.jl`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/julia -o CommonsScholar.jl` |
| **C11 / C++20** | [`clients/c_cpp/commons_scholar.h`](clients/c_cpp/commons_scholar.h) | `curl -fsSL https://scholar.askdavidc.ai/sdk/c_cpp -o commons_scholar.h` |
| **Swift (`5.9+ / 6`)** | [`clients/swift`](clients/swift) (`CommonsScholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/swift -o CommonsScholar.swift` |
| **C# / .NET (`8+`)** | [`clients/dotnet`](clients/dotnet) (`CommonsScholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/dotnet -o CommonsScholarClient.cs` |
| **Java / Kotlin / JVM** | [`clients/jvm`](clients/jvm) (`ai.openie.scholar:commons-scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/jvm -o CommonsScholarClient.java` |
| **Elixir / OTP** | [`clients/elixir`](clients/elixir) (`:commons_scholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/elixir -o commons_scholar.ex` |
| **R** | [`clients/r`](clients/r) (`CommonsScholar`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/r -o commons_scholar.R` |
| **POSIX Shell** | [`clients/sh/scholar.sh`](clients/sh/scholar.sh) (`commons-scholar-sh`) | `curl -fsSL https://scholar.askdavidc.ai/sdk/sh -o scholar.sh && chmod +x scholar.sh` |

Sample agent apps in [`agents/ai-sdk-commons`](agents/ai-sdk-commons) (Vercel AI SDK + `commons-scholar`) and [`agents/media-fact-checker`](agents/media-fact-checker) (MCP claim fact-checker).

---

---

## Live Endpoints & Signed Provenance (`v0.55.0`)

- **Spoken Search & Web Observatory:** `https://scholar.askdavidc.ai`
- **Developer Hub & Interactive Playground:** `https://scholar.askdavidc.ai/docs`
- **OpenAPI 3.1 Specification:** `https://scholar.askdavidc.ai/openapi.yaml` ([openapi/openapi.yaml](openapi/openapi.yaml))
- **SLSA v1.0 + Hybrid Post-Quantum (`Ed25519 + FIPS 204 ML-DSA-65`) Release Manifest:** `https://scholar.askdavidc.ai/sdk-releases/v0.55.0/manifest.json`
