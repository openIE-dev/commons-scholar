# The Commons (`https://scholar.askdavidc.ai`)

> **Search what was said, and hear it said.**
> Timestamped spoken-source search, spoken prior-art timelines, cross-speaker disagreements, and `truth.lock` reference-list retraction screening — built in pure Rust (`21` crates, `wasm32 +simd128`) and open to every AI agent and developer with zero account wall.

`The Commons` (`commons-scholar` `v0.56.0`) indexes **272,400+ verbatim spoken and written claims** across **31,300+ university lectures, conference keynotes, podcasts, museum colloquia, and parliamentary hearings** — each tied to a playable recording timestamp (`#t=`) — alongside **OpenAlex CC0** scholarly context, **73,969 Retraction Watch** records for citation screening, a **two-sided 8-ecosystem media, podcast & interactive capsule gravity well**, and **Scholar × JouleDB** thermodynamic persistence. Responsive across **desktop, laptop, tablet, phone, and spatial headsets** (Meta Quest 3 & Apple Vision Pro).

---

## Core Workflows

1. **Spoken Evidence Search (`/` · `GET /api/ask`)** — Retrieve claim-level quotes with speaker attribution, source authority tier, independent channel-owner corroboration, journal-ready citations (`/idea.bib`, `/idea.csl.json`, `/idea.ris`), and one-click seekable playback.
2. **8-Ecosystem Media Gravity Well & Watch Stage (`/channels` · `/watch` · `/podcasts.xml` · `/manifest.webmanifest`)** — Browse, stream, and subscribe across **Science**, **Patents & IP**, **Mathematics**, **Biology**, **Chemistry**, **STEM & Engineering**, **Art & STEAM**, and **OpenIE Research Radio & TV** (`19` `.m4a`/`.vtt`/Braille episodes + `155` `16:9` & `9:16` films), featuring a 32-bin Bilibili-style Epistemic Danmaku saliency bar, continuous `MediaSession` audio queue, Podcasting 2.0 RSS / OPML 2.0 feeds, and an installable Google Play TWA / PWA with Web Share Target.
3. **Spoken Prior Art (`/prior-art` · `GET /api/prior-art` · `/prior-art.md`)** — Find the earliest dated public disclosure of an idea or mechanism across talks, colloquia, USPTO/WIPO sessions, and CC0 hardware disclosures with verifiable timestamps.
4. **Cross-Speaker Disagreement (`/dialectic` · `GET /api/opportunities`)** — Inspect fault lines where independent speakers or papers directly contradict one another (explicit **non-arbiter**: surfaces contradictions side-by-side, never resolves them).
5. **`truth.lock` Reference & Retraction Screening (`/truth-lock` · `POST /api/truth-lock/audit` · `/truth-lock.sh`)** — Screen `.bib`, `.ris`, `.tex`, `.qmd`, `.typ`, and `.md` bibliographies in GitHub Actions, pre-commit, or the browser against `73,969` Retraction Watch records (plus live Crossref/OpenAlex upstream retraction lookup), `BLAKE3` claim-drift receipts, and `GRIM` / `Statcheck` statistical checks.
6. **Scholar × JouleDB Thermodynamic Substrate & Morphic Seams (`/jouledb` · `GET/POST /api/distinction-receipt` · MCP `scholar_price_per_distinction`)** — Project spoken, Bilibili PBP/danmaku, and Podcasting 2.0 claims into a `10,240`-bit (`1,280 B`) 5-axis Amorphic VSA hologram and `37`-cell deformable attractor tier, minting `scholar-jouledb-ppd/1` `Ed25519` `COSE_Sign1` **Price-Per-Distinction** receipts (`Signed Provenance · Self-Checked`, `non_arbiter = true`, `measured_j ⊥ reported_j ⊥ est_j ⊥ unmetered` — strictly non-mixed) across all 13 `v0.56.0` SDKs (`price_per_distinction`).
7. **Zero-Bloat Sovereign Identity & Two-Sided Publish Studio (`/publish` · `/play` · `/u/<handle>` · `/disclosure/<cid>` · `commons login` · `commons publish`)** — Claim a cryptographic `@handle` in one click via local WebCrypto `Ed25519` (or hardware Passkey at `/access` — zero emails, zero passwords, zero OAuth mazes), and deploy Podcast/Lecture RSS feeds into `frontier.db`, signed §102 defensive prior-art certificates, or opaque-origin CSP-sandboxed (`sandbox="allow-scripts"` + `connect-src 'none'`) interactive Science/Math/Bio/Chem/Art capsules.
8. **Universal Coding Basis Nucleus (`N64`), 8-Station Factory, Post-Git VCS (`VC5`), Kepler `4 KB` MCU Basis, 3-ISA Omni-Compiler + Cleanroom `SOC2`, 5-Plane Certified App Blueprints, Day-30 Flight DST / Autonomous SRE & Certified Calm UI / `WCAG 2.2 AA` / Local-First Sync / Anti-Slopsquatting (`/blueprint` · `/surface` · `/flight` · `/nucleus` · `/factory` · `/vcs` · `/kepler` · `/omni` · `GET /api/surface` · `POST /api/surface/compile` · `GET /api/flight` · `POST /api/flight/simulate` · `GET /api/blueprint` · `POST /api/blueprint/compile` · `GET /api/nucleus` · `GET /api/factory` · `POST /api/factory/run` · `GET /api/vcs` · `POST /api/vcs/simulate` · `GET /api/kepler` · `POST /api/kepler/synthesize` · `GET /api/omni` · `POST /api/omni/compile` · [`openIE-dev/universal-coding-basis`](https://github.com/openIE-dev/universal-coding-basis))** — The 64-element minimum basis nucleus (`8` CS strata × `8` irreducible elements = `NucleusFootprint(u64)`), lights-out automation pipeline, Post-Git Semantic & Binary VCS (`ucb-vcs` `v0.8.0` + `VC5`), `#![no_std]` Zero-LLM `CEGIS` + `8`-Regime `FormJEPA` Synthesizer (`ucb-kepler` `v0.8.0`, `4,096 B` `(72,64)` SECDED `LUT6` bank), **3-ISA Byte-Exact Native Omni-Compiler & `48`-Language Semantic Unsiloer** (`ucb-omni` `v0.8.0`: `240/240` silicon-emulated runs, `22` compute fabrics), **Cleanroom Replay + `SOC2` Verifier** (`ucb-cleanroom` `v0.8.0`), **5-Plane Certified Application Blueprints & `24`-Ecosystem Software Factory Audit** (`ucb-blueprint` `v0.8.0`: `128/128` Multi-Tenant `RLS` probes with `0` leaks), **Day-30 Production Flight Simulator (`Seeded VOPR + Zeller ddmin Shrinker`), `Cedar` `forbid > permit` + `FinOps`/Joule Circuit-Breaker Prover & Zero-Token Closed-Loop SRE Self-Healer** (`ucb-flight` `v0.8.0`), and **Certified Calm UI Hierarchy, `WCAG 2.2 AA` / EU `EAA` (`EN 301 549`) & `7`-Viewport Prover, `RLS`-Scoped Local-First Optimistic Rebase Prover & AI `Slopsquatting` Supply-Chain Eliminator** (`ucb-surface` `v0.8.0`: `18` UI/A11y/Local-First/Supply-Chain platforms audited, `4/4` slop/sync/slopsquatting cliffs blocked, zero-lock-in `HTML/CSS`, `React/TS`, `SwiftUI` & `Flutter` codegen).

### Run `truth.lock` in CI, Pre-Commit, Quarto, Typst, or LaTeX

```yaml
# .github/workflows/truth-lock.yml — GitHub Action (annotations + Markdown Job Summary)
- uses: openIE-dev/commons-scholar@v0.56.0
  with:
    paths: "references.bib manuscript.tex"
```

```bash
# 1-line POSIX shell check (zero install):
curl -fsSL https://scholar.askdavidc.ai/truth-lock.sh | sh -s -- references.bib

# Pre-commit hook (.pre-commit-config.yaml -> repo: https://github.com/openIE-dev/commons-scholar, rev: v0.56.0, hooks: [{id: truth-lock}])
```

---

## Plug Into Any Agent or App (Zero Account Required)

### 1. Claude, ChatGPT, Cursor & Coding Agents (`MCP` · `A2A` · `ACP` · `SKILL.md`)

| Protocol / Connector | Live Endpoint / Command | What It Exposes |
| :--- | :--- | :--- |
| **MCP Core Router (`8` tools)** | `claude mcp add --transport http scholar https://scholar.askdavidc.ai/mcp/core` | Focused spoken-source search, spoken prior art, disagreements, fact-checking, and `truth.lock` screening |
| **Official MCP Registry** | `io.github.openIE-dev/commons-scholar` (`/.well-known/mcp-server.json`) | Live OIDC-verified entry on `registry.modelcontextprotocol.io` (`v0.56.0`) |
| **MCP Full Server (`67` tools)** | `POST https://scholar.askdavidc.ai/mcp` (`commons mcp --db …`) | Full specialist reference, `commons_surface_sync`, `commons_flight_sre`, `commons_app_blueprint`, `commons_omni_cleanroom`, `commons_kepler_zero_llm`, `commons_coding_nucleus`, `commons_software_factory`, `commons_post_git_vcs`, `commons_gravity_channels`, `commons_jouledb_morphic`, `commons_publish_deploy`, and multimodal tool suite |
| **OpenAI SDK Drop-In (`/v1`)** | `OPENAI_BASE_URL=https://scholar.askdavidc.ai/v1` (`OPENAI_API_KEY=scholar-public`) | Zero-code-change `/v1/chat/completions` & `/v1/embeddings` (`scholar-grounded`, `scholar-l0-router`, `scholar-auditor`, `scholar-embed-384`) |
| **Google / LF `A2A 1.0`** | `POST https://scholar.askdavidc.ai/a2a` · `/.well-known/agent-card.json` | `Ed25519`-signed Agent Card + SQLite-WAL durable `message/send`, `tasks/get`, `tasks/cancel` |
| **Dual `ACP` (Editor + REST)** | `POST /acp/rpc` (`commons acp --db …`) · `POST /acp/runs` | Native Editor Agent Client Protocol (`Zed` / IDE JSON-RPC) + Linux Foundation REST ACP |
| **Portable Agent Skill** | `curl -fsSL https://scholar.askdavidc.ai/SKILL.md -O` | Drop-in `SKILL.md` for Claude Code, Cursor, Codex, and Antigravity |
| **Function Toolpacks** | `/api/tools/{openai,anthropic,gemini}.json` + `POST /api/tools/invoke` | Ready-to-pass 8-tool function schemas for raw OpenAI, Anthropic, and Gemini SDKs |

### 2. Hosted Native Package Registries — Unified `commons-scholar` (`v0.56.0`)

Install directly from the spec-compliant package registries hosted on `scholar.askdavidc.ai` (`GET /api/registries`), with SHA-256 / SHA-512 SRI integrity and SLSA v1.0 + hybrid `Ed25519 + FIPS 204 ML-DSA-65` provenance (`/sdk-releases/latest.json`):

```bash
# Python 3.10+ (PEP 503 + PEP 691 Simple Index)
uv pip install --index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar
# or: pip install --extra-index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar==0.56.0

# TypeScript / JavaScript (npm Packument API + SHA-512 SRI)
npm install --registry https://scholar.askdavidc.ai/npm commons-scholar

# Browser / Deno / Bun / Cloudflare Workers (Zero-Build HTTPS ES Module + X-TypeScript-Types)
# import { CommonsClient } from "https://scholar.askdavidc.ai/esm/commons-scholar@0.56.0/index.js";

# Rust 1.100+ (crates.io + RFC 2789 Cargo Sparse Registry)
cargo add commons-scholar
CARGO_REGISTRIES_SCHOLAR_INDEX="sparse+https://scholar.askdavidc.ai/cargo/index/" \
  cargo add --registry scholar commons-scholar

# Go 1.22+ (Go Module Proxy + ?go-get=1 discovery)
GOPROXY=https://scholar.askdavidc.ai/goproxy,direct GONOSUMDB="scholar.askdavidc.ai/*" \
  go get scholar.askdavidc.ai/sdk/go@v0.56.0

# Zig 0.14–0.17+ (.zon tarball)
zig fetch --save https://scholar.askdavidc.ai/sdk-releases/v0.56.0/commons-scholar-zig-0.56.0.tar.gz

# C# / .NET 8+ (NuGet v3 Service Index + FlatContainer)
dotnet add package CommonsScholar --version 0.56.0 --source https://scholar.askdavidc.ai/nuget/v3/index.json

# Java 11+ / Kotlin / JVM (Maven v2 Repository: ai.openie.scholar:commons-scholar:0.56.0)
# Repository URL: https://scholar.askdavidc.ai/maven

# POSIX Shell CLI (SHA-256 verified 1-line installer)
curl -fsSL https://scholar.askdavidc.ai/install.sh | sh
```

### 3. Thirteen Zero-Dependency Native SDKs (`clients/*` & `/sdk/<lang>`)

Every SDK uses **only its language's standard library** (zero third-party runtime dependencies) and passes the `13 × 8` (`104/104`) live wire conformance harness (`bash scripts/sdk-conformance-harness.sh`):

| Language | In-Repo Package (`v0.56.0`) | Single-File HTTPS Vendor |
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

## Local Build, Packaging & Verification

```bash
cd rust
RUSTFLAGS="-C target-feature=+simd128" wasm-pack build crates/commons-wasm --target web --release --out-dir ../commons-cli/src/wasm_pkg
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace

# Package & sign all 13 SDKs + hosted registry artifacts (SLSA v1.0 Ed25519 + FIPS 204 ML-DSA-65):
cd ..
bash scripts/package-sdk-releases.sh
bash scripts/sdk-conformance-harness.sh

# Run local server & Developer Hub (/docs):
cargo run --manifest-path rust/Cargo.toml --release -p commons-cli -- serve --db data/commons.hdb --port 8788

# Run the Headless Chrome CDP E2E & Hardware Verification Suite:
node scripts/browser-360-audit.mjs https://scholar.askdavidc.ai
```

Operations and cloud deployment runbook: [OPERATIONS.md](OPERATIONS.md) · [deploy/README.md](deploy/README.md) · Rights & fair-use posture: [rights_and_licensing.md](rights_and_licensing.md) · Live API & protocol playground: **`https://scholar.askdavidc.ai/docs`**.
