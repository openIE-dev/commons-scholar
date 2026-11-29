# `CommonsScholar` — Zero-Dependency Swift SDK (`v0.55.0`)

Native Swift `5.9+ / 6` `Foundation` `async/await` client for **The Commons** (`https://scholar.askdavidc.ai`).

## Vendor or Add Swift Package

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/swift -o CommonsScholar.swift
```

## Quickstart

```swift
import CommonsScholar

let client = ScholarClient(baseUrl: "https://scholar.askdavidc.ai")
let stats = try await client.stats()
```
