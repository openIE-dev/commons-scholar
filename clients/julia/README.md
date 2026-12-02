# `CommonsScholar.jl` — Zero-Dependency Julia SDK (`v0.59.0`)

Native Julia `1.10+` client (`Downloads` stdlib) for **The Commons** (`https://scholar.askdavidc.ai`).

## Install / Vendor

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/julia -o CommonsScholar.jl
```

## Quickstart

```julia
include("CommonsScholar.jl")
using .CommonsScholar

client = ScholarClient("https://scholar.askdavidc.ai")
println(ask(client, "Landauer limit at 300 K"; top=5))
```
