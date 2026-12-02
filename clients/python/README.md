# `commons-scholar` — Zero-Dependency Python SDK (`v0.66.0`)

Native Python `3.10+` client for **The Commons** (`https://scholar.askdavidc.ai`) using only the Python standard library (`urllib`, `json`, `dataclasses`).

## Install

```bash
# Install from the hosted PEP 503 / PEP 691 PyPI Simple Index:
uv pip install --index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar
# or with pip:
pip install --extra-index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar==0.66.0

# Or vendor the single-file client directly:
curl -fsSL https://scholar.askdavidc.ai/sdk/python -o commons_scholar.py
```

## Quickstart

```python
from commons_scholar import CommonsScholarClient

scholar = CommonsScholarClient("https://scholar.askdavidc.ai")

# 1. Search timestamped spoken claims with verbatim quotes & playable links
ans = scholar.ask("reversible computing energy dissipation", top=5)
for hit in ans["hits"]:
    print(hit.get("speaker"), hit.get("citation"), hit.get("quote"))

# 2. Spoken prior-art timeline, cross-speaker disagreements & truth.lock audit
prior = scholar.prior_art("rotary position embedding")
contested = scholar.opportunities("scaling laws")
audit = scholar.truth_lock_audit("10.1147/rd.53.0183")

# 3. 8-Ecosystem Channels, JouleDB Price-Per-Distinction & Sandboxed Capsules
channels = scholar.channels()
receipt = scholar.jouledb_distinction("Landauer limit", top=4)
caps = scholar.capsules(ecosystem="science")

# 4. OpenAI /v1, Google/LF A2A 1.0, ACP & Calibration Benchmarks
chat = scholar.chat_completions("What is the Landauer limit at 300 K?")
a2a = scholar.a2a_send("Find spoken sources on sparse mixture of experts")
lb = scholar.scholar_bench_leaderboard()
```
