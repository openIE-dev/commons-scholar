# `:commons_scholar` — Zero-Dependency Elixir / OTP SDK (`v0.70.0`)

Native Elixir `1.15+` / OTP (`:httpc`) client for **The Commons** (`https://scholar.askdavidc.ai`).

## Vendor or Mix Install

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/elixir -o commons_scholar.ex
```

```elixir
{:ok, body} = CommonsScholar.ask("Landauer limit at 300 K", base_url: "https://scholar.askdavidc.ai")
```
