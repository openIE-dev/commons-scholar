//! `commons-scholar` — Native Rust SDK for `Commons Scholar` (`https://scholar.askdavidc.ai`).
//!
//! Provides idiomatic typed & JSON access across:
//! - Grounded 7-Axis `ask` and sub-ms `l0_context`
//! - Zero-change-management OpenAI `/v1/chat/completions` & `/v1/embeddings` shims
//! - Google / Linux Foundation `A2A 1.0` (`POST /a2a`) & `ACP` (`POST /acp/runs` & `POST /acp/rpc`)
//! - Universal Function-Calling Toolpacks (`/api/tools/*.json` & `POST /api/tools/invoke`)
//! - Reference Library, Epistemic Forge, `Ontology–Taxonomy–KG`, and `Post-Transcript Multimodal Video Moat`

use serde::de::DeserializeOwned;
use serde::Serialize;
use serde_json::{json, Value};

pub const DEFAULT_BASE_URL: &str = "https://scholar.askdavidc.ai";

#[derive(Debug, thiserror::Error)]
pub enum SdkError {
    #[error("HTTP transport error: {0}")]
    Transport(String),
    #[error("HTTP {status}: {body}")]
    HttpStatus { status: u16, body: String },
    #[error("JSON parse error: {0}")]
    Json(#[from] serde_json::Error),
}

#[derive(Debug, Clone)]
pub struct CommonsScholarClient {
    base_url: String,
    bearer_token: Option<String>,
}

pub type CommonsClient = CommonsScholarClient;

impl Default for CommonsScholarClient {
    fn default() -> Self {
        Self::new(DEFAULT_BASE_URL)
    }
}

impl CommonsScholarClient {
    #[must_use]
    pub fn new(base_url: &str) -> Self {
        let trimmed = base_url.trim().trim_end_matches('/');
        Self {
            base_url: if trimmed.is_empty() {
                DEFAULT_BASE_URL.to_string()
            } else {
                trimmed.to_string()
            },
            bearer_token: None,
        }
    }

    #[must_use]
    pub fn with_bearer_token(mut self, token: impl Into<String>) -> Self {
        self.bearer_token = Some(token.into());
        self
    }

    #[must_use]
    pub fn build_url(&self, route: &str, params: &[(&str, &str)]) -> String {
        let path = if route.starts_with('/') {
            route.to_string()
        } else {
            format!("/{route}")
        };
        let pairs: Vec<String> = params
            .iter()
            .filter(|(_, v)| !v.is_empty())
            .map(|(k, v)| format!("{}={}", url_encode(k), url_encode(v)))
            .collect();
        if pairs.is_empty() {
            format!("{}{}", self.base_url, path)
        } else {
            format!("{}{}?{}", self.base_url, path, pairs.join("&"))
        }
    }

    pub fn get_json<T: DeserializeOwned>(
        &self,
        route: &str,
        params: &[(&str, &str)],
    ) -> Result<T, SdkError> {
        let url = self.build_url(route, params);
        let mut req = ureq::get(&url)
            .header("Accept", "application/json")
            .header("User-Agent", "commons-scholar-rust/0.73.0");
        if let Some(ref tok) = self.bearer_token {
            req = req.header("Authorization", &format!("Bearer {tok}"));
        }
        let mut resp = req.call().map_err(|e| SdkError::Transport(e.to_string()))?;
        let status = resp.status().as_u16();
        let body = resp
            .body_mut()
            .read_to_string()
            .map_err(|e| SdkError::Transport(e.to_string()))?;
        if !(200..300).contains(&status) {
            return Err(SdkError::HttpStatus { status, body });
        }
        Ok(serde_json::from_str(&body)?)
    }

    pub fn post_json<B: Serialize, T: DeserializeOwned>(
        &self,
        route: &str,
        payload: &B,
    ) -> Result<T, SdkError> {
        let url = self.build_url(route, &[]);
        let raw = serde_json::to_string(payload)?;
        let mut req = ureq::post(&url)
            .header("Accept", "application/json")
            .header("Content-Type", "application/json")
            .header("User-Agent", "commons-scholar-rust/0.73.0");
        if let Some(ref tok) = self.bearer_token {
            req = req.header("Authorization", &format!("Bearer {tok}"));
        }
        let mut resp = req
            .send(raw.as_bytes())
            .map_err(|e| SdkError::Transport(e.to_string()))?;
        let status = resp.status().as_u16();
        let body = resp
            .body_mut()
            .read_to_string()
            .map_err(|e| SdkError::Transport(e.to_string()))?;
        if !(200..300).contains(&status) {
            return Err(SdkError::HttpStatus { status, body });
        }
        Ok(serde_json::from_str(&body)?)
    }

    pub fn stats(&self) -> Result<Value, SdkError> {
        self.get_json("/api/stats", &[])
    }

    pub fn ask(&self, query: &str, top: usize) -> Result<Value, SdkError> {
        let top_s = top.to_string();
        self.get_json("/api/ask", &[("q", query), ("top", &top_s)])
    }

    pub fn l0_context(&self, task: &str) -> Result<Value, SdkError> {
        self.get_json("/api/ecosystem/agent-context", &[("task", task)])
    }

    pub fn chat_completions(&self, model: &str, prompt: &str) -> Result<Value, SdkError> {
        let m = if model.trim().is_empty() {
            "scholar-grounded"
        } else {
            model
        };
        self.post_json(
            "/v1/chat/completions",
            &json!({
                "model": m,
                "messages": [{"role": "user", "content": prompt}],
                "stream": false
            }),
        )
    }

    pub fn a2a_send(&self, text: &str, skill_id: &str) -> Result<Value, SdkError> {
        let sk = if skill_id.trim().is_empty() {
            "commons_ask"
        } else {
            skill_id
        };
        self.post_json(
            "/a2a",
            &json!({
                "jsonrpc": "2.0",
                "id": 1,
                "method": "message/send",
                "params": {
                    "skillId": sk,
                    "message": { "role": "user", "parts": [{ "kind": "text", "text": text }] }
                }
            }),
        )
    }

    pub fn acp_run(&self, prompt: &str) -> Result<Value, SdkError> {
        self.post_json(
            "/acp/runs",
            &json!({
                "agent_name": "commons-scholar",
                "input": [{ "role": "user", "parts": [{ "content_type": "text/plain", "content": prompt }] }]
            }),
        )
    }

    pub fn invoke_tool(&self, name: &str, arguments: Value) -> Result<Value, SdkError> {
        self.post_json("/api/tools/invoke", &json!({ "name": name, "arguments": arguments }))
    }

    pub fn reference(&self, slug: &str, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        let route = format!("/api/reference/{}", slug.trim_matches('/'));
        if let Some(body) = custom {
            self.post_json(&route, body)
        } else {
            self.get_json(&route, &[("q", query)])
        }
    }

    pub fn training_commons(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("training-commons", query, custom)
    }

    pub fn tufazip_codec(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("tufazip-codec", query, custom)
    }

    pub fn wai1_tufa_archive(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("wai1-tufa-archive", query, custom)
    }

    pub fn multimodal_mdl_scheduler(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("multimodal-mdl-scheduler", query, custom)
    }

    pub fn scholar_bench(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("scholar-bench", query, custom)
    }

    pub fn scholar_bench_leaderboard(&self, query: &str) -> Result<Value, SdkError> {
        self.get_json("/api/reference/scholar-bench", &[("mode", "leaderboard"), ("q", query)])
    }

    pub fn walden_lineage(&self, query: &str, custom: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("walden-lineage", query, custom)
    }

    pub fn sdk_registry(&self) -> Result<Value, SdkError> {
        self.get_json("/api/reference/sdk-registry", &[])
    }

    pub fn slsa_provenance(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/slsa-provenance", body),
            None => self.get_json("/api/reference/slsa-provenance", &[]),
        }
    }

    pub fn scholar_bench_score_trace(&self, trace_payload: Option<&Value>) -> Result<Value, SdkError> {
        match trace_payload {
            Some(body) => self.post_json("/api/reference/scholar-bench?mode=score_trace", body),
            None => self.get_json("/api/reference/scholar-bench", &[("mode", "score_trace")]),
        }
    }

    pub fn tufa_delta_sync(&self, from_gen: Option<u64>) -> Result<Value, SdkError> {
        match from_gen {
            Some(g) => self.get_json("/api/reference/tufa-delta-sync", &[("from_gen", &g.to_string())]),
            None => self.get_json("/api/reference/tufa-delta-sync", &[]),
        }
    }

    pub fn pq_dual_attest(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/pq-dual-attest", body),
            None => self.get_json("/api/reference/pq-dual-attest", &[]),
        }
    }

    pub fn opfs_delta_patcher(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/opfs-delta-patcher", body),
            None => self.get_json("/api/reference/opfs-delta-patcher", &[]),
        }
    }

    pub fn rekor_tlog(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/rekor-tlog", body),
            None => self.get_json("/api/reference/rekor-tlog", &[]),
        }
    }

    pub fn cross_domain_triangulation(&self, query: &str, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("cross-domain-triangulation", query, custom_payload)
    }

    pub fn witness_quorum(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/witness-quorum", body),
            None => self.get_json("/api/reference/witness-quorum", &[]),
        }
    }

    pub fn retraction_cascade(&self, query: &str, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("retraction-cascade", query, custom_payload)
    }

    pub fn oidc_trusted_publish(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/oidc-trusted-publish", body),
            None => self.get_json("/api/reference/oidc-trusted-publish", &[]),
        }
    }

    pub fn architecture_360(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/architecture-360", body),
            None => self.get_json("/api/reference/architecture-360", &[]),
        }
    }

    pub fn tlog_witness_protocol(&self, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        match custom_payload {
            Some(body) => self.post_json("/api/reference/tlog-witness-protocol", body),
            None => self.get_json("/api/reference/tlog-witness-protocol", &[]),
        }
    }

    pub fn retraction_autoremediate(&self, query: &str, custom_payload: Option<&Value>) -> Result<Value, SdkError> {
        self.reference("retraction-autoremediate", query, custom_payload)
    }

    pub fn rabitq_r2_shard(&self, query: &str) -> Result<Value, SdkError> {
        let params = if query.is_empty() { vec![] } else { vec![("q", query)] };
        self.get_json("/api/reference/rabitq-r2-shard", &params)
    }

    pub fn prior_art(&self, query: &str, n: usize) -> Result<Value, SdkError> {
        let n_s = n.to_string();
        self.get_json("/api/prior-art", &[("q", query), ("n", &n_s)])
    }

    pub fn opportunities(&self, query: &str, n: usize) -> Result<Value, SdkError> {
        let n_s = n.to_string();
        self.get_json("/api/opportunities", &[("q", query), ("n", &n_s)])
    }

    pub fn truth_lock_audit(&self, refs: &str) -> Result<Value, SdkError> {
        self.post_json("/api/truth-lock/audit", &json!({ "refs": refs }))
    }

    pub fn channels(&self, query: &str) -> Result<Value, SdkError> {
        self.get_json("/api/channels", &[("q", query)])
    }

    pub fn channel(&self, slug: &str, query: &str, limit: usize) -> Result<Value, SdkError> {
        let lim_s = limit.to_string();
        let route = format!("/api/channels/{}", slug.trim_matches('/'));
        self.get_json(&route, &[("q", query), ("limit", &lim_s)])
    }

    pub fn watch(&self, media_id: &str, channel: &str) -> Result<Value, SdkError> {
        self.get_json("/api/watch", &[("v", media_id), ("ch", channel)])
    }

    pub fn jouledb_distinction(&self, query: &str, top: usize) -> Result<Value, SdkError> {
        let top_s = top.to_string();
        self.get_json("/api/jouledb/distinction", &[("q", query), ("top", &top_s)])
    }

    pub fn distinction_receipt(&self, query: &str, top: usize) -> Result<Value, SdkError> {
        let top_s = (if top == 0 { 8 } else { top }).to_string();
        self.get_json("/api/distinction-receipt", &[("q", query), ("top", &top_s)])
    }

    pub fn price_per_distinction(&self, query: &str, top: usize) -> Result<Value, SdkError> {
        self.distinction_receipt(query, top)
    }

    pub fn jouledb_amorphic(&self, query: &str) -> Result<Value, SdkError> {
        self.get_json("/api/jouledb/amorphic", &[("q", query)])
    }

    pub fn jouledb_seams(&self, seam: &str) -> Result<Value, SdkError> {
        self.get_json("/api/jouledb/seams", &[("seam", seam)])
    }

    pub fn jouledb_ledger(&self) -> Result<Value, SdkError> {
        self.get_json("/api/jouledb/ledger", &[])
    }

    pub fn identity(&self, handle: &str) -> Result<Value, SdkError> {
        let clean = handle.trim().trim_start_matches('@');
        self.get_json(&format!("/api/identity/{clean}"), &[])
    }

    pub fn claim_identity(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/identity/claim", payload)
    }

    pub fn capsules(&self, ecosystem: &str) -> Result<Value, SdkError> {
        self.get_json("/api/capsules", &[("ecosystem", ecosystem)])
    }

    pub fn creator_channel(&self, handle: &str) -> Result<Value, SdkError> {
        let clean = handle.trim().trim_start_matches('@');
        self.get_json(&format!("/api/u/{clean}"), &[])
    }

    pub fn disclosure(&self, cid: &str) -> Result<Value, SdkError> {
        let clean = cid.trim_matches('/');
        self.get_json(&format!("/api/disclosure/{clean}"), &[])
    }

    pub fn publish_capsule(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/publish/capsule", payload)
    }

    pub fn publish_disclosure(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/publish/disclosure", payload)
    }

    pub fn publish_feed(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/publish/feed", payload)
    }

    pub fn coding_nucleus(&self, stratum: &str, full: bool) -> Result<Value, SdkError> {
        let mut params = Vec::new();
        if !stratum.is_empty() {
            params.push(("stratum", stratum));
        }
        if full {
            params.push(("full", "1"));
        }
        self.get_json("/api/nucleus", &params)
    }

    pub fn nucleus_decompose(&self, code: &str, lang: &str) -> Result<Value, SdkError> {
        self.post_json("/api/nucleus/decompose", &json!({ "code": code, "lang": lang }))
    }

    pub fn nucleus_sweep(&self, files: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/nucleus/sweep", &json!({ "files": files }))
    }

    pub fn nucleus_repair(&self, files: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/nucleus/repair", &json!({ "files": files }))
    }

    pub fn legacy_lift(&self, code: &str, dialect: &str) -> Result<Value, SdkError> {
        self.post_json("/api/nucleus/legacy-lift", &json!({ "code": code, "dialect": dialect }))
    }

    pub fn software_factory(&self) -> Result<Value, SdkError> {
        self.get_json("/api/factory", &[])
    }

    pub fn software_factory_run(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/factory/run", payload)
    }

    pub fn post_git_vcs(&self, tribe: Option<&str>) -> Result<Value, SdkError> {
        match tribe {
            Some(t) if !t.is_empty() => self.get_json("/api/vcs", &[("tribe", t)]),
            _ => self.get_json("/api/vcs", &[]),
        }
    }

    pub fn post_git_vcs_simulate(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/vcs/simulate", payload)
    }

    pub fn kepler_zero_llm(&self, era: Option<&str>) -> Result<Value, SdkError> {
        match era {
            Some(e) if !e.is_empty() => self.get_json("/api/kepler", &[("era", e)]),
            _ => self.get_json("/api/kepler", &[]),
        }
    }

    pub fn kepler_synthesize(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/kepler/synthesize", payload)
    }

    pub fn omni_cleanroom(&self, family: Option<&str>) -> Result<Value, SdkError> {
        match family {
            Some(f) if !f.is_empty() => self.get_json("/api/omni", &[("family", f)]),
            _ => self.get_json("/api/omni", &[]),
        }
    }

    pub fn omni_compile(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/omni/compile", payload)
    }

    pub fn app_blueprint(&self, camp: Option<&str>) -> Result<Value, SdkError> {
        match camp {
            Some(c) if !c.is_empty() => self.get_json("/api/blueprint", &[("camp", c)]),
            _ => self.get_json("/api/blueprint", &[]),
        }
    }

    pub fn app_blueprint_compile(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/blueprint/compile", payload)
    }

    pub fn flight_sre(&self, camp: Option<&str>) -> Result<Value, SdkError> {
        match camp {
            Some(c) if !c.is_empty() => self.get_json("/api/flight", &[("camp", c)]),
            _ => self.get_json("/api/flight", &[]),
        }
    }

    pub fn flight_simulate(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/flight/simulate", payload)
    }

    pub fn surface_sync(&self, camp: Option<&str>) -> Result<Value, SdkError> {
        match camp {
            Some(c) if !c.is_empty() => self.get_json("/api/surface", &[("camp", c)]),
            _ => self.get_json("/api/surface", &[]),
        }
    }

    pub fn surface_compile(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/surface/compile", payload)
    }

    pub fn form_cleanroom(&self) -> Result<Value, SdkError> {
        self.get_json("/api/form", &[])
    }

    pub fn form_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/form/verify", payload)
    }

    pub fn hourglass_v1(&self) -> Result<Value, SdkError> {
        self.get_json("/api/hourglass", &[])
    }

    pub fn hourglass_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/hourglass/verify", payload)
    }

    pub fn cospan_interfaces(&self) -> Result<Value, SdkError> {
        self.get_json("/api/cospan", &[])
    }

    pub fn cospan_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/cospan/verify", payload)
    }

    pub fn fabric_r1_r5(&self) -> Result<Value, SdkError> {
        self.get_json("/api/fabric", &[])
    }

    pub fn fabric_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/fabric/verify", payload)
    }

    pub fn open_standards(&self) -> Result<Value, SdkError> {
        self.get_json("/api/standards", &[])
    }

    pub fn standards_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/standards/verify", payload)
    }

    pub fn substrate_24(&self) -> Result<Value, SdkError> {
        self.get_json("/api/substrate", &[])
    }

    pub fn substrate_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/substrate/verify", payload)
    }

    pub fn liquid_silicon(&self) -> Result<Value, SdkError> {
        self.get_json("/api/silicon", &[])
    }

    pub fn liquid_silicon_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/silicon/verify", payload)
    }

    pub fn quantum_spice(&self) -> Result<Value, SdkError> {
        self.get_json("/api/quantum", &[])
    }

    pub fn quantum_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/quantum/verify", payload)
    }

    pub fn formulaic_dreaming(&self) -> Result<Value, SdkError> {
        self.get_json("/api/dreaming", &[])
    }

    pub fn dreaming_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/dreaming/verify", payload)
    }

    pub fn ucb_bonding(&self) -> Result<Value, SdkError> {
        self.get_json("/api/bonding", &[])
    }

    pub fn bonding_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/bonding/verify", payload)
    }

    pub fn ucb_threebody(&self) -> Result<Value, SdkError> {
        self.get_json("/api/threebody", &[])
    }

    pub fn threebody_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/threebody/verify", payload)
    }

    pub fn ucb_lstar(&self) -> Result<Value, SdkError> {
        self.get_json("/api/lstar", &[])
    }

    pub fn lstar_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/lstar/verify", payload)
    }

    pub fn global_coverage(&self) -> Result<Value, SdkError> {
        self.get_json("/api/global-coverage", &[])
    }

    pub fn global_coverage_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/global-coverage/verify", payload)
    }

    pub fn ucb_liquid(&self) -> Result<Value, SdkError> {
        self.get_json("/api/liquid", &[])
    }

    pub fn liquid_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/liquid/verify", payload)
    }

    pub fn ucb_treesitter(&self) -> Result<Value, SdkError> {
        self.get_json("/api/treesitter", &[])
    }

    pub fn treesitter_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/treesitter/verify", payload)
    }

    pub fn scholar_picks(&self) -> Result<Value, SdkError> {
        self.get_json("/api/picks", &[])
    }

    pub fn picks_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/picks/verify", payload)
    }

    pub fn scientific_plates(&self, plate_id: &str) -> Result<Value, SdkError> {
        if plate_id.is_empty() {
            self.get_json("/api/plates", &[])
        } else {
            self.get_json("/api/plates", &[("plate_id", plate_id)])
        }
    }

    pub fn native_apps(&self) -> Result<Value, SdkError> {
        self.get_json("/api/apps", &[])
    }

    pub fn dial_stations(&self, region: &str, mood: &str) -> Result<Value, SdkError> {
        let mut params: Vec<(&str, &str)> = Vec::new();
        if !region.is_empty() {
            params.push(("region", region));
        }
        if !mood.is_empty() {
            params.push(("mood", mood));
        }
        self.get_json("/api/dial", &params)
    }

    pub fn dial_verify(&self, payload: &Value) -> Result<Value, SdkError> {
        self.post_json("/api/dial/verify", payload)
    }
}

fn url_encode(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for b in s.bytes() {
        if b.is_ascii_alphanumeric() || matches!(b, b'-' | b'_' | b'.' | b'~') {
            out.push(b as char);
        } else {
            out.push_str(&format!("%{b:02X}"));
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builds_encoded_urls_cleanly() {
        let c = CommonsScholarClient::new("https://scholar.askdavidc.ai/");
        assert_eq!(
            c.build_url("/api/ask", &[("q", "40 nm RRAM"), ("top", "4")]),
            "https://scholar.askdavidc.ai/api/ask?q=40%20nm%20RRAM&top=4"
        );
        assert_eq!(
            c.build_url("/api/distinction-receipt", &[("q", "Landauer limit"), ("top", "8")]),
            "https://scholar.askdavidc.ai/api/distinction-receipt?q=Landauer%20limit&top=8"
        );
    }

    #[test]
    fn live_ephemeral_server_conformance_when_env_set() {
        let Ok(live_url) = std::env::var("COMMONS_LIVE_URL") else {
            return;
        };
        if live_url.trim().is_empty() {
            return;
        }
        let c = CommonsScholarClient::new(&live_url);
        assert!(c.ask("Landauer", 3).is_ok());
        assert!(c.l0_context("checked_sub").is_ok());
        assert!(c.chat_completions("scholar-grounded", "Verify Landauer").is_ok());
        assert!(c.a2a_send("Audit Landauer", "commons_ask").is_ok());
        assert!(c.acp_run("Check SI").is_ok());
        let lb = c.scholar_bench_leaderboard("").expect("leaderboard");
        assert_eq!(lb["winner_model_id"], "commons-scholar-v48-firewall");
        let wl = c.walden_lineage("", None).expect("walden");
        assert!(wl["complete_triad_count"].as_u64().unwrap_or(0) >= 2);
        let reg = c.sdk_registry().expect("sdk_registry");
        assert_eq!(reg["sdk_version"], "0.73.0");
        let slsa = c.slsa_provenance(None).expect("slsa_provenance");
        assert_eq!(slsa["dsse_ed25519_verified"], true);
        let tr = c.scholar_bench_score_trace(None).expect("score_trace");
        assert_eq!(tr["evaluated_task_count"], 4);
        let dl = c.tufa_delta_sync(None).expect("tufa_delta_sync");
        assert_eq!(dl["wai1_magic"], "WAI1");
        let pq = c.pq_dual_attest(None).expect("pq_dual_attest");
        assert_eq!(pq["composite_dual_verified"], true);
        let op = c.opfs_delta_patcher(None).expect("opfs_delta_patcher");
        assert_eq!(op["state_transition_verified"], true);
        let tl = c.rekor_tlog(None).expect("rekor_tlog");
        assert_eq!(tl["append_only_consistency_verified"], true);
        let cd = c.cross_domain_triangulation("", None).expect("cross_domain");
        assert_eq!(cd["all_13_publish_preflight_passed"], true);
        let wq = c.witness_quorum(None).expect("witness_quorum");
        assert_eq!(wq["quorum_met"], true);
        let rc = c.retraction_cascade("", None).expect("retraction_cascade");
        assert!(rc["direct_d1_zombie_count"].as_u64().unwrap_or(0) >= 1);
        let oidc = c.oidc_trusted_publish(None).expect("oidc_trusted_publish");
        assert_eq!(oidc["all_13_trusted_publish_ready"], true);
        let a360 = c.architecture_360(None).expect("architecture_360");
        assert_eq!(a360["end_to_end_zero_manual_closed_loop"], true);
        let twp = c.tlog_witness_protocol(None).expect("tlog_witness_protocol");
        assert_eq!(twp["http_status"], 200);
        let rem = c.retraction_autoremediate("", None).expect("retraction_autoremediate");
        assert_eq!(rem["all_tainted_pins_remediated"], true);
        let rbs = c.rabitq_r2_shard("Landauer").expect("rabitq_r2_shard");
        assert_eq!(rbs["index"]["wai1_magic"], "WAI1");
        let ls = c.ucb_lstar().expect("ucb_lstar");
        assert_eq!(ls["ucb_version"], "2.1.0");
    }
}
