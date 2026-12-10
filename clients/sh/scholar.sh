#!/bin/sh
# Commons Scholar — Zero-Dependency POSIX Shell SDK & CLI v0.73.0 (`scholar.sh`)
# Usage:
#   ./scholar.sh ask "Landauer limit"
#   ./scholar.sh l0 "checked subtraction"
#   ./scholar.sh scholar-bench
#   ./scholar.sh scholar-bench-leaderboard
#   ./scholar.sh walden-lineage "nature10872"
#   ./scholar.sh tufazip-codec "tufazip"
#   ./scholar.sh training-commons "thermodynamic"

set -eu
SCHOLAR_SDK_VERSION="0.73.0"
SCHOLAR_URL="${COMMONS_SCHOLAR_URL:-https://scholar.askdavidc.ai}"
SCHOLAR_URL="${SCHOLAR_URL%/}"

cmd="${1:-help}"
shift || true

case "$cmd" in
  version)
    printf "%s\n" "${SCHOLAR_SDK_VERSION}"
    ;;
  stats)
    curl -fsSL "${SCHOLAR_URL}/api/stats"
    ;;
  ask)
    q="${1:?query required}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/ask"
    ;;
  prior-art)
    q="${1:?query required}"
    fmt="${2:-json}"
    if [ "$fmt" = "md" ] || [ "$fmt" = "markdown" ]; then
      curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/prior-art.md"
    else
      curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/prior-art"
    fi
    ;;
  truth-lock)
    if [ "$#" -eq 0 ]; then
      echo "Usage: $0 truth-lock <file.bib|file.ris|DOI...>" >&2
      exit 1
    fi
    tmp_tl="$(mktemp "${TMPDIR:-/tmp}/scholar-tl.XXXXXX")"
    trap 'rm -f "$tmp_tl"' EXIT INT TERM
    for item in "$@"; do
      if [ -f "$item" ]; then
        cat "$item" >> "$tmp_tl"
        printf "\n" >> "$tmp_tl"
      else
        printf "%s\n" "$item" >> "$tmp_tl"
      fi
    done
    curl -fsSL -X POST "${SCHOLAR_URL}/api/truth-lock/audit" \
      -H "Content-Type: text/plain; charset=utf-8" \
      --data-binary "@${tmp_tl}"
    ;;
  l0)
    task="${1:?task required}"
    curl -fsSL --get --data-urlencode "task=${task}" "${SCHOLAR_URL}/api/ecosystem/agent-context"
    ;;
  chat)
    prompt="${1:?prompt required}"
    esc_p=$(printf '%s' "$prompt" | sed 's/\\/\\\\/g; s/"/\\"/g')
    curl -fsSL -X POST "${SCHOLAR_URL}/v1/chat/completions" \
      -H "Content-Type: application/json" \
      -d "{\"model\":\"scholar-grounded\",\"messages\":[{\"role\":\"user\",\"content\":\"${esc_p}\"}]}"
    ;;
  a2a)
    msg="${1:?message required}"
    esc_m=$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g')
    curl -fsSL -X POST "${SCHOLAR_URL}/a2a" \
      -H "Content-Type: application/json" \
      -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"message/send\",\"params\":{\"message\":{\"role\":\"user\",\"parts\":[{\"kind\":\"text\",\"text\":\"${esc_m}\"}]}}}"
    ;;
  acp)
    msg="${1:?prompt required}"
    esc_m=$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g')
    curl -fsSL -X POST "${SCHOLAR_URL}/acp/runs" \
      -H "Content-Type: application/json" \
      -d "{\"agent_name\":\"commons-scholar\",\"input\":[{\"role\":\"user\",\"parts\":[{\"content_type\":\"text/plain\",\"content\":\"${esc_m}\"}]}]}"
    ;;
  scholar-bench)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "live_eval=1" --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/scholar-bench"
    ;;
  scholar-bench-leaderboard)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "mode=leaderboard" --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/scholar-bench"
    ;;
  walden-lineage)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/walden-lineage"
    ;;
  tufazip-codec)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/tufazip-codec"
    ;;
  wai1-tufa-archive)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/wai1-tufa-archive"
    ;;
  multimodal-mdl-scheduler)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/multimodal-mdl-scheduler"
    ;;
  training-commons)
    q="${1:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/training-commons"
    ;;
  sdk-registry)
    curl -fsSL "${SCHOLAR_URL}/api/reference/sdk-registry"
    ;;
  slsa-provenance)
    curl -fsSL "${SCHOLAR_URL}/api/reference/slsa-provenance"
    ;;
  tufa-delta-sync)
    curl -fsSL "${SCHOLAR_URL}/api/reference/tufa-delta-sync"
    ;;
  pq-dual-attest)
    curl -fsSL "${SCHOLAR_URL}/api/reference/pq-dual-attest"
    ;;
  opfs-delta-patcher)
    curl -fsSL "${SCHOLAR_URL}/api/reference/opfs-delta-patcher"
    ;;
  rekor-tlog)
    curl -fsSL "${SCHOLAR_URL}/api/reference/rekor-tlog"
    ;;
  cross-domain-triangulation)
    curl -fsSL "${SCHOLAR_URL}/api/reference/cross-domain-triangulation"
    ;;
  witness-quorum)
    curl -fsSL "${SCHOLAR_URL}/api/reference/witness-quorum"
    ;;
  retraction-cascade)
    curl -fsSL "${SCHOLAR_URL}/api/reference/retraction-cascade"
    ;;
  oidc-trusted-publish)
    curl -fsSL "${SCHOLAR_URL}/api/reference/oidc-trusted-publish"
    ;;
  architecture-360)
    curl -fsSL "${SCHOLAR_URL}/api/reference/architecture-360"
    ;;
  tlog-witness-protocol)
    curl -fsSL "${SCHOLAR_URL}/api/reference/tlog-witness-protocol"
    ;;
  retraction-autoremediate)
    curl -fsSL "${SCHOLAR_URL}/api/reference/retraction-autoremediate"
    ;;
  rabitq-r2-shard)
    curl -fsSL "${SCHOLAR_URL}/api/reference/rabitq-r2-shard"
    ;;
  channels)
    slug="${1:-}"
    if [ -n "$slug" ]; then
      curl -fsSL "${SCHOLAR_URL}/api/channels/${slug#/}"
    else
      curl -fsSL "${SCHOLAR_URL}/api/channels"
    fi
    ;;
  watch)
    v="${1:?media_id required}"
    curl -fsSL --get --data-urlencode "v=${v}" "${SCHOLAR_URL}/api/watch"
    ;;
  jouledb|distinction)
    q="${1:-Landauer limit}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/jouledb/distinction"
    ;;
  distinction-receipt|price-per-distinction|ppd)
    q="${1:-Landauer limit}"
    top="${2:-8}"
    curl -fsSL --get --data-urlencode "q=${q}" --data-urlencode "top=${top}" "${SCHOLAR_URL}/api/distinction-receipt"
    ;;
  capsules)
    eco="${1:-}"
    curl -fsSL --get --data-urlencode "ecosystem=${eco}" "${SCHOLAR_URL}/api/capsules"
    ;;
  identity)
    h="${1:?handle required}"
    curl -fsSL "${SCHOLAR_URL}/api/identity/${h#@}"
    ;;
  nucleus|coding-nucleus)
    stratum="${1:-}"
    if [ -n "$stratum" ]; then
      curl -fsSL --get --data-urlencode "stratum=${stratum}" "${SCHOLAR_URL}/api/nucleus"
    else
      curl -fsSL "${SCHOLAR_URL}/api/nucleus"
    fi
    ;;
  nucleus-decompose)
    code="${1:?code snippet required}"
    lang="${2:-rust}"
    curl -fsSL --get --data-urlencode "code=${code}" --data-urlencode "lang=${lang}" "${SCHOLAR_URL}/api/nucleus/decompose"
    ;;
  nucleus-sweep)
    curl -fsSL "${SCHOLAR_URL}/api/nucleus/sweep"
    ;;
  nucleus-repair)
    curl -fsSL "${SCHOLAR_URL}/api/nucleus/repair"
    ;;
  legacy-lift)
    code="${1:-}"
    dialect="${2:-}"
    if [ -n "$code" ]; then
      curl -fsSL --get --data-urlencode "code=${code}" --data-urlencode "dialect=${dialect}" "${SCHOLAR_URL}/api/nucleus/legacy-lift"
    else
      curl -fsSL "${SCHOLAR_URL}/api/nucleus/legacy-lift"
    fi
    ;;
  factory|software-factory)
    spec="${1:-}"
    if [ -n "$spec" ]; then
      curl -fsSL --get --data-urlencode "spec=${spec}" "${SCHOLAR_URL}/api/factory/run"
    else
      curl -fsSL "${SCHOLAR_URL}/api/factory"
    fi
    ;;
  vcs|post-git-vcs)
    op="${1:-}"
    if [ -n "$op" ]; then
      curl -fsSL --get --data-urlencode "op=${op}" "${SCHOLAR_URL}/api/vcs/simulate"
    else
      curl -fsSL "${SCHOLAR_URL}/api/vcs"
    fi
    ;;
  kepler|zero-llm)
    sym="${1:-}"
    if [ -n "$sym" ]; then
      curl -fsSL --get --data-urlencode "symbol=${sym}" "${SCHOLAR_URL}/api/kepler/synthesize"
    else
      curl -fsSL "${SCHOLAR_URL}/api/kepler"
    fi
    ;;
  omni|cleanroom)
    kern="${1:-}"
    if [ -n "$kern" ]; then
      curl -fsSL --get --data-urlencode "kernel=${kern}" "${SCHOLAR_URL}/api/omni/compile"
    else
      curl -fsSL "${SCHOLAR_URL}/api/omni"
    fi
    ;;
  blueprint|blueprints)
    bp="${1:-}"
    if [ -n "$bp" ]; then
      curl -fsSL --get --data-urlencode "blueprint=${bp}" "${SCHOLAR_URL}/api/blueprint/compile"
    else
      curl -fsSL "${SCHOLAR_URL}/api/blueprint"
    fi
    ;;
  flight|flight-sre)
    topo="${1:-}"
    if [ -n "$topo" ]; then
      curl -fsSL --get --data-urlencode "topology=${topo}" "${SCHOLAR_URL}/api/flight/simulate"
    else
      curl -fsSL "${SCHOLAR_URL}/api/flight"
    fi
    ;;
  surface|surface-sync|ui-surface)
    surf="${1:-}"
    if [ -n "$surf" ]; then
      curl -fsSL --get --data-urlencode "surface=${surf}" "${SCHOLAR_URL}/api/surface/compile"
    else
      curl -fsSL "${SCHOLAR_URL}/api/surface"
    fi
    ;;
  form|form-cleanroom)
    kern="${1:-}"
    if [ -n "$kern" ]; then
      curl -fsSL --get --data-urlencode "kernel=${kern}" "${SCHOLAR_URL}/api/form/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/form"
    fi
    ;;
  hourglass|hourglass-v1)
    kern="${1:-}"
    if [ -n "$kern" ]; then
      curl -fsSL --get --data-urlencode "kernel=${kern}" "${SCHOLAR_URL}/api/hourglass/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/hourglass"
    fi
    ;;
  cospan|interfaces|cospan-v1.1)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/cospan/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/cospan"
    fi
    ;;
  fabric|r1-r5|competence)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/fabric/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/fabric"
    fi
    ;;
  standards|open-standards|joulespec)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/standards/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/standards"
    fi
    ;;
  substrate|jouleplan|pool-mesh)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/substrate/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/substrate"
    fi
    ;;
  silicon|liquid-silicon|fpos)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/silicon/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/silicon"
    fi
    ;;
  quantum|qec-spice|post-layout)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/quantum/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/quantum"
    fi
    ;;
  dreaming|formulaic|radhard)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/dreaming/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/dreaming"
    fi
    ;;
  bonding|arrive|handoff)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/bonding/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/bonding"
    fi
    ;;
  threebody|three-body-solution|v2-basis)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/threebody/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/threebody"
    fi
    ;;
  lstar|ideal-language|ruler-12117)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/lstar/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/lstar"
    fi
    ;;
  global-coverage|global|sota-360)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset_id=${preset}" "${SCHOLAR_URL}/api/global-coverage/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/global-coverage"
    fi
    ;;
  liquid|liquid-score|warehouse-clutch)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/liquid/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/liquid"
    fi
    ;;
  treesitter|cst|sensory-raid)
    preset="${1:-}"
    if [ -n "$preset" ]; then
      curl -fsSL --get --data-urlencode "preset=${preset}" "${SCHOLAR_URL}/api/treesitter/verify"
    else
      curl -fsSL "${SCHOLAR_URL}/api/treesitter"
    fi
    ;;
  picks)
    curl -fsSL "${SCHOLAR_URL}/api/picks"
    ;;
  picks-verify)
    preset="${1:-clean-hn-distinct-author-50pct-frame-truth-lock}"
    curl -fsSL --get --data-urlencode "preset_id=${preset}" "${SCHOLAR_URL}/api/picks/verify"
    ;;
  plates)
    pid="${1:-rram-40nm-landauer}"
    curl -fsSL --get --data-urlencode "plate_id=${pid}" "${SCHOLAR_URL}/api/plates"
    ;;
  apps)
    curl -fsSL "${SCHOLAR_URL}/api/apps"
    ;;
  dial)
    region="${1:-}"
    if [ -n "$region" ]; then
      curl -fsSL --get --data-urlencode "region=${region}" "${SCHOLAR_URL}/api/dial"
    else
      curl -fsSL "${SCHOLAR_URL}/api/dial"
    fi
    ;;
  dial-verify)
    preset="${1:-clean-dial-36-stations-7-regions-10-moods}"
    curl -fsSL --get --data-urlencode "preset_id=${preset}" "${SCHOLAR_URL}/api/dial/verify"
    ;;
  ref)
    slug="${1:?reference slug required}"
    q="${2:-}"
    curl -fsSL --get --data-urlencode "q=${q}" "${SCHOLAR_URL}/api/reference/${slug#/}"
    ;;
  *)
    printf "Usage: %s {version|stats|ask|prior-art|truth-lock|channels|watch|jouledb|distinction-receipt|price-per-distinction|nucleus|nucleus-decompose|nucleus-sweep|capsules|identity|l0|chat|a2a|acp|scholar-bench|scholar-bench-leaderboard|walden-lineage|tufazip-codec|wai1-tufa-archive|multimodal-mdl-scheduler|training-commons|ref} [args...]\n" "$0" >&2
    exit 1
    ;;
esac
