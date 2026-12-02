# `commons-scholar` — Native Rust SDK (`v0.59.0`)

Idiomatic blocking Rust client for **The Commons** (`https://scholar.askdavidc.ai`) covering timestamped spoken-evidence search (`ask`), spoken prior art (`prior_art`), cross-speaker disagreements (`opportunities`), `truth.lock` retraction verification (`truth_lock_audit`), 8-ecosystem channels & Danmaku watch (`channels`, `watch`), Scholar × JouleDB Price-Per-Distinction receipts (`jouledb_distinction`), Zero-Password Ed25519 identity & capsules (`identity`, `capsules`, `publish_capsule`), OpenAI `/v1`, `A2A 1.0`, `ACP`, `ScholarBench-2026`, and `OpenAlex Walden` lineage.

## Install from `crates.io` (or Hosted Cargo Sparse Registry)

```bash
cargo add commons-scholar

# Or from the self-hosted RFC 2789 Cargo Sparse Registry:
CARGO_REGISTRIES_SCHOLAR_INDEX="sparse+https://scholar.askdavidc.ai/cargo/index/" \
  cargo add --registry scholar commons-scholar
```

Or vendor the single-file client directly:

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/rust -o commons_scholar_sdk.rs
```

## Quickstart

```rust
use commons_scholar::CommonsScholarClient;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let client = CommonsScholarClient::new("https://scholar.askdavidc.ai");
    let ans = client.ask("Landauer limit at 300 K", 5)?;
    println!("hits: {}", ans["hits"]);
    let prior = client.prior_art("transformer architecture", 5)?;
    println!("earliest disclosure: {}", prior["earliest"]);
    let receipt = client.jouledb_distinction("reversible computing", 4)?;
    println!("receipt schema: {}", receipt["schema"]);
    Ok(())
}
```
