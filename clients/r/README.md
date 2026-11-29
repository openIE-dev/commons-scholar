# `CommonsScholar` — Zero-Dependency R SDK (`v0.55.0`)

Base-R client for **The Commons** (`https://scholar.askdavidc.ai`) returning native data structures for spoken-source search, prior-art timelines, and quantitative reference queries.

## Install / Source

```r
source("https://scholar.askdavidc.ai/sdk/r")
res <- commons_scholar_ask("Landauer limit at 300 K", base_url = "https://scholar.askdavidc.ai")
```
