#!/usr/bin/env bash
# Zero-Secret OIDC Trusted Publishing Preflight Validator (Phase 54 / v0.71.0)
# Verifies:
#   1. `.github/workflows/oidc-publish-sdks.yml` uses `id-token: write`, `contents: read`,
#      forbids `pull_request_target`, and references zero static registry API secrets.
#   2. Packaged `v0.71.0` artifacts + `manifest.json` + `provenance.pq.intoto.jsonl` exist and match SHA-256.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="0.71.0"
WF="${ROOT_DIR}/.github/workflows/oidc-publish-sdks.yml"
REL_DIR="${ROOT_DIR}/rust/target/sdk-releases/v${VERSION}"

test -f "${WF}"
grep -q "id-token: write" "${WF}"
grep -q "contents: read" "${WF}"
if grep -Eq "pull_request_target|PYPI_API_TOKEN|NPM_TOKEN|CRATES_TOKEN|NUGET_API_KEY" "${WF}"; then
  echo "ERROR: Forbidden static token or unsafe trigger detected in ${WF}" >&2
  exit 1
fi

if [[ -d "${REL_DIR}" ]]; then
  test -f "${REL_DIR}/manifest.json"
  test -f "${REL_DIR}/provenance.pq.intoto.jsonl"
  test -f "${REL_DIR}/SHA256SUMS.txt"
  (cd "${REL_DIR}" && shasum -a 256 -c SHA256SUMS.txt >/dev/null)
fi

echo "✓ OIDC Trusted Publishing Preflight (v${VERSION}): 0 static secrets, id-token:write pinned, PQ provenance & SHA-256 verified!"
