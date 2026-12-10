"""Zero-dependency Python client for Commons Scholar (`https://scholar.askdavidc.ai`).

Covers Adaptive-RAG `ask`, spoken `prior_art` & `opportunities`, `truth.lock` retraction audits,
8-ecosystem `channels` & `watch`, Scholar x JouleDB `jouledb_distinction` & `distinction_receipt`,
Zero-Password Ed25519 `identity`, `capsules`, & `publish_*`, OpenAI-compatible `/v1`,
Google/LF `A2A 1.0`, `ACP`, toolpacks, and Reference / Forge / Ontology / Video Moat APIs.
"""

from __future__ import annotations

import json
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass
from typing import Any


class CommonsScholarError(RuntimeError):
    """Raised on non-2xx HTTP responses from Commons Scholar."""

    def __init__(self, status: int, body: str) -> None:
        super().__init__(f"Commons Scholar HTTP {status}: {body[:240]}")
        self.status = status
        self.body = body


@dataclass
class CommonsScholarClient:
    base_url: str = "https://scholar.askdavidc.ai"
    bearer_token: str | None = None
    timeout_s: float = 30.0

    def _headers(self, extra: dict[str, str] | None = None) -> dict[str, str]:
        hdrs = {
            "Accept": "application/json",
            "User-Agent": "commons-scholar-python/0.73.0",
        }
        if self.bearer_token:
            hdrs["Authorization"] = f"Bearer {self.bearer_token}"
        if extra:
            hdrs.update(extra)
        return hdrs

    def _url(self, route: str, params: dict[str, Any] | None = None) -> str:
        root = self.base_url.rstrip("/")
        clean_route = route if route.startswith("/") else f"/{route}"
        if not params:
            return f"{root}{clean_route}"
        filtered = {
            k: ("1" if v is True else "0" if v is False else str(v))
            for k, v in params.items()
            if v is not None and v != ""
        }
        qs = urllib.parse.urlencode(filtered)
        return f"{root}{clean_route}?{qs}" if qs else f"{root}{clean_route}"

    def get_json(self, route: str, params: dict[str, Any] | None = None) -> dict[str, Any] | list[Any]:
        req = urllib.request.Request(self._url(route, params), headers=self._headers(), method="GET")
        try:
            with urllib.request.urlopen(req, timeout=self.timeout_s) as resp:
                raw = resp.read().decode("utf-8")
                return json.loads(raw)
        except urllib.error.HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            raise CommonsScholarError(exc.code, body) from exc

    def post_json(self, route: str, payload: dict[str, Any]) -> dict[str, Any] | list[Any]:
        data = json.dumps(payload).encode("utf-8")
        req = urllib.request.Request(
            self._url(route),
            data=data,
            headers=self._headers({"Content-Type": "application/json"}),
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=self.timeout_s) as resp:
                raw = resp.read().decode("utf-8")
                return json.loads(raw) if raw.strip() else {}
        except urllib.error.HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            raise CommonsScholarError(exc.code, body) from exc

    # ── Core Epistemic & L0 Competence Endpoints ────────────────────────────

    def stats(self) -> dict[str, Any]:
        return self.get_json("/api/stats")  # type: ignore[return-value]

    def ask(
        self,
        query: str,
        *,
        top: int = 6,
        mode: str | None = None,
        synth: bool = False,
        dense: bool | None = None,
        rerank: bool | None = None,
    ) -> dict[str, Any]:
        return self.get_json(
            "/api/ask",
            {"q": query, "top": top, "mode": mode, "synth": synth, "dense": dense, "rerank": rerank},
        )  # type: ignore[return-value]

    def l0_context(self, task: str) -> dict[str, Any]:
        return self.get_json("/api/ecosystem/agent-context", {"task": task})  # type: ignore[return-value]

    # ── Zero-Change-Management Protocol Shims (OpenAI /v1, A2A, ACP, Toolpacks) ──

    def chat_completions(
        self,
        prompt_or_messages: str | list[dict[str, Any]],
        *,
        model: str = "scholar-grounded",
    ) -> dict[str, Any]:
        messages = (
            [{"role": "user", "content": prompt_or_messages}]
            if isinstance(prompt_or_messages, str)
            else prompt_or_messages
        )
        return self.post_json("/v1/chat/completions", {"model": model, "messages": messages, "stream": False})  # type: ignore[return-value]

    def embeddings(self, inputs: str | list[str], *, model: str = "scholar-embed-384") -> dict[str, Any]:
        return self.post_json("/v1/embeddings", {"model": model, "input": inputs})  # type: ignore[return-value]

    def a2a_send(self, text: str, *, skill_id: str = "commons_ask", req_id: int = 1) -> dict[str, Any]:
        return self.post_json(
            "/a2a",
            {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": "message/send",
                "params": {
                    "skillId": skill_id,
                    "message": {"role": "user", "parts": [{"kind": "text", "text": text}]},
                },
            },
        )  # type: ignore[return-value]

    def acp_run(self, prompt: str, *, agent_name: str = "commons-scholar") -> dict[str, Any]:
        return self.post_json(
            "/acp/runs",
            {
                "agent_name": agent_name,
                "input": [{"role": "user", "parts": [{"content_type": "text/plain", "content": prompt}]}],
            },
        )  # type: ignore[return-value]

    def toolpack(self, provider: str = "openai") -> list[Any] | dict[str, Any]:
        if provider not in {"openai", "anthropic", "gemini"}:
            raise ValueError(f"Unsupported provider: {provider}")
        return self.get_json(f"/api/tools/{provider}.json")

    def invoke_tool(self, name: str, arguments: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.post_json("/api/tools/invoke", {"name": name, "arguments": arguments or {}})  # type: ignore[return-value]

    # ── Reference, Forge, Ontology-Taxonomy-KG & Multimodal Video Moat ──────

    def reference(self, slug: str, *, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        clean = slug.strip("/")
        if payload is not None:
            return self.post_json(f"/api/reference/{clean}", payload)  # type: ignore[return-value]
        return self.get_json(f"/api/reference/{clean}", {"q": query})  # type: ignore[return-value]

    def ontology_spine(self, query: str = "thermodynamic", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("ontology-spine", query=query, payload=payload)

    def cospan_ode(self, query: str = "seihr", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("categorical-ode", query=query, payload=payload)

    def video_hub_ingest(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("video-hub-ingest", query=query, payload=payload)

    def omni_video_align(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("omni-video-align", query=query, payload=payload)

    def c2pa_provenance(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("c2pa-provenance", query=query, payload=payload)

    def video_moat_economics(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("video-moat-economics", query=query, payload=payload)

    def training_commons(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("training-commons", query=query, payload=payload)

    def scaling_pruning(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("scaling-pruning", query=query, payload=payload)

    def federated_superlearner(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("federated-superlearner", query=query, payload=payload)

    def tufazip_codec(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("tufazip-codec", query=query, payload=payload)

    def compression_benchmark(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("compression-benchmark", query=query, payload=payload)

    def wai1_tufa_archive(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("wai1-tufa-archive", query=query, payload=payload)

    def multimodal_mdl_scheduler(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("multimodal-mdl-scheduler", query=query, payload=payload)

    def scholar_bench(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("scholar-bench", query=query, payload=payload)

    def scholar_bench_leaderboard(self, query: str = "") -> dict[str, Any]:
        return self.get_json("/api/reference/scholar-bench", {"mode": "leaderboard", "q": query})

    def walden_lineage(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("walden-lineage", query=query, payload=payload)

    def sdk_registry(self) -> dict[str, Any]:
        return self.get_json("/api/reference/sdk-registry", {})

    def slsa_provenance(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/slsa-provenance", payload)
        return self.get_json("/api/reference/slsa-provenance", {})

    def scholar_bench_score_trace(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/scholar-bench?mode=score_trace", payload)
        return self.get_json("/api/reference/scholar-bench", {"mode": "score_trace"})

    def tufa_delta_sync(self, from_gen: int | None = None) -> dict[str, Any]:
        params = {"from_gen": str(from_gen)} if from_gen is not None else {}
        return self.get_json("/api/reference/tufa-delta-sync", params)

    def pq_dual_attest(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/pq-dual-attest", payload)
        return self.get_json("/api/reference/pq-dual-attest", {})

    def opfs_delta_patcher(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/opfs-delta-patcher", payload)
        return self.get_json("/api/reference/opfs-delta-patcher", {})

    def rekor_tlog(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/rekor-tlog", payload)
        return self.get_json("/api/reference/rekor-tlog", {})

    def cross_domain_triangulation(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("cross-domain-triangulation", query=query, payload=payload)

    def witness_quorum(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/witness-quorum", payload)
        return self.get_json("/api/reference/witness-quorum", {})

    def retraction_cascade(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("retraction-cascade", query=query, payload=payload)

    def oidc_trusted_publish(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/oidc-trusted-publish", payload)
        return self.get_json("/api/reference/oidc-trusted-publish", {})

    def architecture_360(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/architecture-360", payload)
        return self.get_json("/api/reference/architecture-360", {})

    def tlog_witness_protocol(self, payload: dict[str, Any] | None = None) -> dict[str, Any]:
        if payload is not None:
            return self.post_json("/api/reference/tlog-witness-protocol", payload)
        return self.get_json("/api/reference/tlog-witness-protocol", {})

    def retraction_autoremediate(self, query: str = "", payload: dict[str, Any] | None = None) -> dict[str, Any]:
        return self.reference("retraction-autoremediate", query=query, payload=payload)

    def rabitq_r2_shard(self, query: str = "") -> dict[str, Any]:
        params = {"q": query} if query else {}
        return self.get_json("/api/reference/rabitq-r2-shard", params)

    def truth_lock_audit(
        self,
        refs: str | list[str] = "",
        claims: list[str] | None = None,
        artifact_name: str = "reference-audit-truth.lock",
    ) -> dict[str, Any]:
        payload: dict[str, Any] = {"refs": refs, "artifact_name": artifact_name}
        if claims:
            payload["claims"] = claims
        return self.post_json("/api/truth-lock/audit", payload)  # type: ignore[return-value]

    # ── Spoken Prior Art, Disagreements & Works ─────────────────────────────

    def prior_art(self, query: str, *, n: int = 12) -> dict[str, Any]:
        return self.get_json("/api/prior-art", {"q": query, "n": n})  # type: ignore[return-value]

    def opportunities(self, query: str, *, n: int = 12, top: int = 16) -> dict[str, Any]:
        return self.get_json("/api/opportunities", {"q": query, "n": n, "top": top})  # type: ignore[return-value]

    def corroborated(self, *, min_sources: int = 2, n: int = 20) -> dict[str, Any]:
        return self.get_json("/api/corroborated", {"min": min_sources, "n": n})  # type: ignore[return-value]

    def living(self, *, n: int = 20, modality: str | None = None) -> dict[str, Any]:
        return self.get_json("/api/living", {"n": n, "modality": modality})  # type: ignore[return-value]

    def idea(self, idea_id: str) -> dict[str, Any]:
        return self.get_json("/api/idea", {"id": idea_id})  # type: ignore[return-value]

    def works(self, query: str, *, partner: bool = True, n: int = 12) -> dict[str, Any]:
        return self.get_json("/api/works", {"q": query, "partner": partner, "n": n})  # type: ignore[return-value]

    # ── 8-Ecosystem Gravity Well (`/api/channels`, `/api/watch`) ────────────

    def channels(self, query: str = "") -> dict[str, Any]:
        return self.get_json("/api/channels", {"q": query})  # type: ignore[return-value]

    def channel(self, slug: str, *, query: str = "", limit: int = 24) -> dict[str, Any]:
        clean = slug.strip("/")
        return self.get_json(f"/api/channels/{clean}", {"q": query, "limit": limit})  # type: ignore[return-value]

    def watch(self, media_id: str = "", *, url: str = "", channel: str = "") -> dict[str, Any]:
        return self.get_json("/api/watch", {"v": media_id, "url": url, "ch": channel})  # type: ignore[return-value]

    # ── Scholar × JouleDB Amorphic Store & Price-Per-Distinction Receipts ───

    def jouledb_distinction(self, query: str, *, top: int = 6) -> dict[str, Any]:
        return self.get_json("/api/jouledb/distinction", {"q": query, "top": top})  # type: ignore[return-value]

    def distinction_receipt(self, query: str, *, top: int = 8) -> dict[str, Any]:
        return self.get_json("/api/distinction-receipt", {"q": query, "top": top})  # type: ignore[return-value]

    def price_per_distinction(self, query: str, *, top: int = 8) -> dict[str, Any]:
        return self.get_json("/api/distinction-receipt", {"q": query, "top": top})  # type: ignore[return-value]

    def jouledb_amorphic(self, query: str = "reversible computing") -> dict[str, Any]:
        return self.get_json("/api/jouledb/amorphic", {"q": query})  # type: ignore[return-value]

    def jouledb_seams(self, seam: str = "all") -> dict[str, Any]:
        return self.get_json("/api/jouledb/seams", {"seam": seam})  # type: ignore[return-value]

    def jouledb_ledger(self) -> dict[str, Any]:
        return self.get_json("/api/jouledb/ledger")  # type: ignore[return-value]

    # ── Zero-Password Ed25519 Identity & Two-Sided Publish Studio ───────────

    def identity(self, handle: str) -> dict[str, Any]:
        clean = handle.strip().lstrip("@")
        return self.get_json(f"/api/identity/{clean}")  # type: ignore[return-value]

    def claim_identity(
        self,
        handle: str,
        pubkey_hex: str,
        sig_hex: str,
        *,
        display_name: str = "",
    ) -> dict[str, Any]:
        return self.post_json(
            "/api/identity/claim",
            {
                "handle": handle.strip().lstrip("@"),
                "pubkey_hex": pubkey_hex,
                "sig_hex": sig_hex,
                "display_name": display_name,
            },
        )  # type: ignore[return-value]

    def capsules(self, *, ecosystem: str = "", handle: str = "") -> dict[str, Any]:
        return self.get_json("/api/capsules", {"ecosystem": ecosystem, "handle": handle})  # type: ignore[return-value]

    def creator_channel(self, handle: str) -> dict[str, Any]:
        clean = handle.strip().lstrip("@")
        return self.get_json(f"/api/u/{clean}")  # type: ignore[return-value]

    def disclosure(self, cid: str) -> dict[str, Any]:
        return self.get_json(f"/api/disclosure/{cid.strip('/')}")  # type: ignore[return-value]

    def publish_capsule(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/publish/capsule", payload)  # type: ignore[return-value]

    def publish_disclosure(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/publish/disclosure", payload)  # type: ignore[return-value]

    def publish_feed(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/publish/feed", payload)  # type: ignore[return-value]

    # ── Universal Coding Basis Nucleus (N64) & Unprompted SWE-sweep ──────────

    def coding_nucleus(self, *, stratum: str = "", full: bool = False) -> dict[str, Any]:
        params: dict[str, Any] = {}
        if stratum:
            params["stratum"] = stratum
        if full:
            params["full"] = "1"
        return self.get_json("/api/nucleus", params)  # type: ignore[return-value]

    def nucleus_decompose(self, code: str, *, lang: str = "rust") -> dict[str, Any]:
        return self.post_json("/api/nucleus/decompose", {"code": code, "lang": lang})  # type: ignore[return-value]

    def nucleus_sweep(self, files: list[dict[str, str]]) -> dict[str, Any]:
        return self.post_json("/api/nucleus/sweep", {"files": files})  # type: ignore[return-value]

    def nucleus_repair(self, files: list[dict[str, str]]) -> dict[str, Any]:
        return self.post_json("/api/nucleus/repair", {"files": files})  # type: ignore[return-value]

    def legacy_lift(self, code: str, *, dialect: str = "") -> dict[str, Any]:
        payload: dict[str, Any] = {"code": code}
        if dialect:
            payload["dialect"] = dialect
        return self.post_json("/api/nucleus/legacy-lift", payload)  # type: ignore[return-value]

    def software_factory(self) -> dict[str, Any]:
        return self.get_json("/api/factory")  # type: ignore[return-value]

    def software_factory_run(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/factory/run", payload)  # type: ignore[return-value]

    def post_git_vcs(self, *, tribe: str = "") -> dict[str, Any]:
        params = {"tribe": tribe} if tribe else None
        return self.get_json("/api/vcs", params)  # type: ignore[return-value]

    def post_git_vcs_simulate(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/vcs/simulate", payload)  # type: ignore[return-value]

    def kepler_zero_llm(self, *, era: str = "") -> dict[str, Any]:
        params = {"era": era} if era else None
        return self.get_json("/api/kepler", params)  # type: ignore[return-value]

    def kepler_synthesize(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/kepler/synthesize", payload)  # type: ignore[return-value]

    def omni_cleanroom(self, *, family: str = "") -> dict[str, Any]:
        params = {"family": family} if family else None
        return self.get_json("/api/omni", params)  # type: ignore[return-value]

    def omni_compile(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/omni/compile", payload)  # type: ignore[return-value]

    def app_blueprint(self, *, camp: str = "") -> dict[str, Any]:
        params = {"camp": camp} if camp else None
        return self.get_json("/api/blueprint", params)  # type: ignore[return-value]

    def app_blueprint_compile(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/blueprint/compile", payload)  # type: ignore[return-value]

    def flight_sre(self, *, camp: str = "") -> dict[str, Any]:
        params = {"camp": camp} if camp else None
        return self.get_json("/api/flight", params)  # type: ignore[return-value]

    def flight_simulate(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/flight/simulate", payload)  # type: ignore[return-value]

    def surface_sync(self, *, camp: str = "") -> dict[str, Any]:
        params = {"camp": camp} if camp else None
        return self.get_json("/api/surface", params)  # type: ignore[return-value]

    def surface_compile(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/surface/compile", payload)  # type: ignore[return-value]

    def form_cleanroom(self) -> dict[str, Any]:
        return self.get_json("/api/form", None)  # type: ignore[return-value]

    def form_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/form/verify", payload)  # type: ignore[return-value]

    def hourglass_v1(self) -> dict[str, Any]:
        return self.get_json("/api/hourglass", None)  # type: ignore[return-value]

    def hourglass_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/hourglass/verify", payload)  # type: ignore[return-value]

    def cospan_interfaces(self) -> dict[str, Any]:
        return self.get_json("/api/cospan", None)  # type: ignore[return-value]

    def cospan_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/cospan/verify", payload)  # type: ignore[return-value]

    def fabric_r1_r5(self) -> dict[str, Any]:
        return self.get_json("/api/fabric", None)  # type: ignore[return-value]

    def fabric_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/fabric/verify", payload)  # type: ignore[return-value]

    def open_standards(self) -> dict[str, Any]:
        return self.get_json("/api/standards", None)  # type: ignore[return-value]

    def standards_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/standards/verify", payload)  # type: ignore[return-value]

    def substrate_24(self) -> dict[str, Any]:
        return self.get_json("/api/substrate", None)  # type: ignore[return-value]

    def substrate_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/substrate/verify", payload)  # type: ignore[return-value]

    def liquid_silicon(self) -> dict[str, Any]:
        return self.get_json("/api/silicon", None)  # type: ignore[return-value]

    def liquid_silicon_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/silicon/verify", payload)  # type: ignore[return-value]

    def quantum_spice(self) -> dict[str, Any]:
        return self.get_json("/api/quantum", None)  # type: ignore[return-value]

    def quantum_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/quantum/verify", payload)  # type: ignore[return-value]

    def formulaic_dreaming(self) -> dict[str, Any]:
        return self.get_json("/api/dreaming", None)  # type: ignore[return-value]

    def dreaming_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/dreaming/verify", payload)  # type: ignore[return-value]

    def ucb_bonding(self) -> dict[str, Any]:
        return self.get_json("/api/bonding", None)  # type: ignore[return-value]

    def bonding_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/bonding/verify", payload)  # type: ignore[return-value]

    def ucb_threebody(self) -> dict[str, Any]:
        return self.get_json("/api/threebody", None)  # type: ignore[return-value]

    def threebody_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/threebody/verify", payload)  # type: ignore[return-value]

    def ucb_lstar(self) -> dict[str, Any]:
        return self.get_json("/api/lstar", None)  # type: ignore[return-value]

    def lstar_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/lstar/verify", payload)  # type: ignore[return-value]

    def global_coverage(self) -> dict[str, Any]:
        return self.get_json("/api/global-coverage", None)  # type: ignore[return-value]

    def global_coverage_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/global-coverage/verify", payload)  # type: ignore[return-value]

    def ucb_liquid(self) -> dict[str, Any]:
        return self.get_json("/api/liquid", None)  # type: ignore[return-value]

    def liquid_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/liquid/verify", payload)  # type: ignore[return-value]

    def ucb_treesitter(self) -> dict[str, Any]:
        return self.get_json("/api/treesitter", None)  # type: ignore[return-value]

    def treesitter_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/treesitter/verify", payload)  # type: ignore[return-value]

    def scholar_picks(self) -> dict[str, Any]:
        return self.get_json("/api/picks", None)  # type: ignore[return-value]

    def picks_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/picks/verify", payload)  # type: ignore[return-value]

    def scientific_plates(self, plate_id: str = "") -> dict[str, Any]:
        params = {"plate_id": plate_id} if plate_id else None
        return self.get_json("/api/plates", params)  # type: ignore[return-value]

    def native_apps(self) -> dict[str, Any]:
        return self.get_json("/api/apps", None)  # type: ignore[return-value]

    def dial_stations(self, region: str = "", mood: str = "") -> dict[str, Any]:
        params = {}
        if region:
            params["region"] = region
        if mood:
            params["mood"] = mood
        return self.get_json("/api/dial", params or None)  # type: ignore[return-value]

    def dial_verify(self, payload: dict[str, Any]) -> dict[str, Any]:
        return self.post_json("/api/dial/verify", payload)  # type: ignore[return-value]


