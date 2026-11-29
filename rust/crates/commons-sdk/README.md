# `commons-scholar` — Native Rust SDK (`v0.55.0`)

Typed blocking Rust client for **The Commons** (`https://scholar.askdavidc.ai`) covering timestamped spoken-evidence search (`ask`), spoken prior art (`prior_art`), cross-speaker disagreements (`opportunities`), `truth.lock` verification, OpenAI `/v1`, `A2A 1.0`, `ACP`, `ScholarBench-2026`, and `OpenAlex Walden` lineage.

## Install from Hosted RFC 2789 Cargo Sparse Registry

```bash
CARGO_REGISTRIES_SCHOLAR_INDEX="sparse+https://scholar.askdavidc.ai/cargo/index/" \
  cargo add --registry scholar commons-scholar
```

Or vendor the zero-dependency stdlib single-file client directly:

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/rust -o commons_scholar_sdk.rs
```

## Quickstart

```rust
use commons_scholar::{AskOptions, CommonsClient};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let client = CommonsClient::new("https://scholar.askdavidc.ai");
    let ans = client.ask("Landauer limit at 300 K", &AskOptions::default())?;
    for hit in &ans.hits {
        println!("{:?} -> {}", hit.speaker, hit.citation);
    }
    let prior = client.prior_art("transformer architecture", Some(5))?;
    println!("earliest disclosure: {:?}", prior.earliest);
    Ok(())
}
```
