"""
CommonsScholar — Zero-External-Dependency Native Julia SDK (`CommonsScholar.jl`, v0.73.0)
Uses only Julia stdlib `Downloads` + `IOBuffer` for grounded 7-Axis `ask`, `l0_context`,
8-Ecosystem `channels`, `jouledb_distinction`, `capsules`, OpenAI `/v1/chat/completions`,
`A2A 1.0`, `ACP`, `ScholarBench-2026` Leaderboard, `OpenAlex Walden` Lineage, and `Hourglass v1.0.0`.
"""
module CommonsScholar

using Downloads

export SDK_VERSION, ScholarClient, build_url, get_raw, post_raw, ask, ask_raw, l0_context_raw,
       chat_completions_raw, a2a_send_raw, acp_run_raw, reference_raw,
       scholar_bench_raw, scholar_bench_leaderboard_raw, walden_lineage_raw,
       tufazip_codec_raw, wai1_tufa_archive_raw, multimodal_mdl_scheduler_raw, training_commons_raw,
       sdk_registry_raw, channels_raw, jouledb_distinction_raw, distinction_receipt_raw, price_per_distinction, capsules_raw, coding_nucleus_raw, nucleus_decompose_raw, software_factory_raw, legacy_lift_raw, post_git_vcs_raw, post_git_vcs_simulate_raw, kepler_zero_llm_raw, kepler_synthesize_raw, omni_cleanroom_raw, omni_compile_raw, app_blueprint_raw, app_blueprint_compile_raw, flight_sre_raw, flight_simulate_raw, surface_sync_raw, surface_compile_raw, form_cleanroom_raw, form_verify_raw, hourglass_v1_raw, hourglass_verify_raw, cospan_interfaces_raw, cospan_verify_raw, fabric_r1_r5_raw, fabric_verify_raw, open_standards_raw, standards_verify_raw, substrate_24_raw, substrate_verify_raw, liquid_silicon_raw, liquid_silicon_verify_raw, quantum_spice_raw, quantum_verify_raw, formulaic_dreaming_raw, dreaming_verify_raw, ucb_bonding_raw, bonding_verify_raw, ucb_threebody_raw, threebody_verify_raw, ucb_lstar_raw, lstar_verify_raw, global_coverage_raw, global_coverage_verify_raw, ucb_liquid_raw, liquid_verify_raw, ucb_treesitter_raw, treesitter_verify_raw, scholar_picks_raw, picks_verify_raw, scientific_plates_raw, native_apps_raw, dial_stations_raw, dial_verify_raw, prior_art_raw

const SDK_VERSION = "0.73.0"

Base.@kwdef struct ScholarClient
    base_url::String = "https://scholar.askdavidc.ai"
    bearer_token::Union{Nothing,String} = nothing
    timeout_s::Float64 = 30.0
end

ScholarClient(url::AbstractString) = ScholarClient(base_url=String(url))

function _percent_encode(s::AbstractString)::String
    io = IOBuffer()
    for b in codeunits(String(s))
        if (b >= UInt8('a') && b <= UInt8('z')) ||
           (b >= UInt8('A') && b <= UInt8('Z')) ||
           (b >= UInt8('0') && b <= UInt8('9')) ||
           b == UInt8('-') || b == UInt8('_') || b == UInt8('.') || b == UInt8('~')
            write(io, b)
        else
            write(io, '%', uppercase(string(b, base=16, pad=2)))
        end
    end
    return String(take!(io))
end

function _json_escape(s::AbstractString)::String
    replace(String(s), "\\" => "\\\\", "\"" => "\\\"", "\n" => "\\n", "\r" => "\\r", "\t" => "\\t")
end

function build_url(client::ScholarClient, route::AbstractString; params::Vector{Pair{String,String}}=Pair{String,String}[])
    root = rstrip(client.base_url, '/')
    clean = startswith(route, "/") ? route : "/" * route
    kept = [string(_percent_encode(k), "=", _percent_encode(v)) for (k, v) in params if !isempty(v)]
    isempty(kept) ? string(root, clean) : string(root, clean, "?", join(kept, "&"))
end

function _headers(client::ScholarClient; json_body::Bool=false)
    h = Pair{String,String}[
        "Accept" => "application/json",
        "User-Agent" => "commons-scholar-julia/0.73.0",
    ]
    json_body && push!(h, "Content-Type" => "application/json")
    if client.bearer_token !== nothing && !isempty(client.bearer_token)
        push!(h, "Authorization" => "Bearer " * client.bearer_token)
    end
    return h
end

function get_raw(client::ScholarClient, route::AbstractString; params::Vector{Pair{String,String}}=Pair{String,String}[])::String
    buf = IOBuffer()
    Downloads.request(build_url(client, route; params=params); method="GET", headers=_headers(client), output=buf, timeout=client.timeout_s)
    return String(take!(buf))
end

function post_raw(client::ScholarClient, route::AbstractString, json_payload::AbstractString)::String
    out = IOBuffer()
    inp = IOBuffer(String(json_payload))
    Downloads.request(build_url(client, route); method="POST", headers=_headers(client; json_body=true), input=inp, output=out, timeout=client.timeout_s)
    return String(take!(out))
end

ask_raw(c::ScholarClient, q::AbstractString; top::Int=6) =
    get_raw(c, "/api/ask"; params=["q" => String(q), "top" => string(top)])

l0_context_raw(c::ScholarClient, task::AbstractString) =
    get_raw(c, "/api/ecosystem/agent-context"; params=["task" => String(task)])

chat_completions_raw(c::ScholarClient, prompt::AbstractString; model::AbstractString="scholar-grounded") =
    post_raw(c, "/v1/chat/completions",
        "{\"model\":\"$(_json_escape(model))\",\"messages\":[{\"role\":\"user\",\"content\":\"$(_json_escape(prompt))\"}],\"stream\":false}")

a2a_send_raw(c::ScholarClient, text::AbstractString; skill_id::AbstractString="commons_ask") =
    post_raw(c, "/a2a",
        "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"message/send\",\"params\":{\"skillId\":\"$(_json_escape(skill_id))\",\"message\":{\"role\":\"user\",\"parts\":[{\"kind\":\"text\",\"text\":\"$(_json_escape(text))\"}]}}}")

acp_run_raw(c::ScholarClient, prompt::AbstractString) =
    post_raw(c, "/acp/runs",
        "{\"agent_name\":\"commons-scholar\",\"input\":[{\"role\":\"user\",\"parts\":[{\"content_type\":\"text/plain\",\"content\":\"$(_json_escape(prompt))\"}]}]}")

reference_raw(c::ScholarClient, slug::AbstractString; q::AbstractString="") =
    get_raw(c, "/api/reference/" * strip(String(slug), '/'); params=["q" => String(q)])

scholar_bench_raw(c::ScholarClient; q::AbstractString="", live_eval::Bool=false) =
    get_raw(c, "/api/reference/scholar-bench"; params=["q" => String(q), "live_eval" => (live_eval ? "1" : "")])

scholar_bench_leaderboard_raw(c::ScholarClient; q::AbstractString="") =
    get_raw(c, "/api/reference/scholar-bench"; params=["mode" => "leaderboard", "q" => String(q)])

walden_lineage_raw(c::ScholarClient; q::AbstractString="") =
    reference_raw(c, "walden-lineage"; q=q)

tufazip_codec_raw(c::ScholarClient; q::AbstractString="") =
    reference_raw(c, "tufazip-codec"; q=q)

wai1_tufa_archive_raw(c::ScholarClient; q::AbstractString="") =
    reference_raw(c, "wai1-tufa-archive"; q=q)

multimodal_mdl_scheduler_raw(c::ScholarClient; q::AbstractString="") =
    reference_raw(c, "multimodal-mdl-scheduler"; q=q)

training_commons_raw(c::ScholarClient; q::AbstractString="") =
    reference_raw(c, "training-commons"; q=q)

sdk_registry_raw(c::ScholarClient) =
    reference_raw(c, "sdk-registry")

ask(c::ScholarClient, q::AbstractString; top::Int=6) = ask_raw(c, q; top=top)

prior_art_raw(c::ScholarClient, q::AbstractString; n::Int=12) =
    get_raw(c, "/api/prior-art"; params=["q" => String(q), "n" => string(n)])

channels_raw(c::ScholarClient; slug::AbstractString="") =
    isempty(strip(String(slug), '/')) ? get_raw(c, "/api/channels") : get_raw(c, "/api/channels/" * strip(String(slug), '/'))

jouledb_distinction_raw(c::ScholarClient, q::AbstractString; top::Int=6) =
    get_raw(c, "/api/jouledb/distinction"; params=["q" => String(q), "top" => string(top)])

distinction_receipt_raw(c::ScholarClient, q::AbstractString; top::Int=8) =
    get_raw(c, "/api/distinction-receipt"; params=["q" => String(q), "top" => string(top)])

price_per_distinction(c::ScholarClient, q::AbstractString; top::Int=8) =
    distinction_receipt_raw(c, q; top=top)

capsules_raw(c::ScholarClient; ecosystem::AbstractString="") =
    get_raw(c, "/api/capsules"; params=["ecosystem" => String(ecosystem)])

coding_nucleus_raw(c::ScholarClient; stratum::AbstractString="") =
    isempty(String(stratum)) ? get_raw(c, "/api/nucleus") : get_raw(c, "/api/nucleus"; params=["stratum" => String(stratum)])

nucleus_decompose_raw(c::ScholarClient, code::AbstractString; lang::AbstractString="rust") =
    get_raw(c, "/api/nucleus/decompose"; params=["code" => String(code), "lang" => String(lang)])

software_factory_raw(c::ScholarClient) =
    get_raw(c, "/api/factory")

legacy_lift_raw(c::ScholarClient, code::AbstractString; dialect::AbstractString="") =
    get_raw(c, "/api/nucleus/legacy-lift"; params=["code" => String(code), "dialect" => String(dialect)])

post_git_vcs_raw(c::ScholarClient; tribe::AbstractString="") =
    isempty(String(tribe)) ? get_raw(c, "/api/vcs") : get_raw(c, "/api/vcs"; params=["tribe" => String(tribe)])

post_git_vcs_simulate_raw(c::ScholarClient; op::AbstractString="merge") =
    get_raw(c, "/api/vcs/simulate"; params=["op" => String(op)])

kepler_zero_llm_raw(c::ScholarClient; era::AbstractString="") =
    isempty(String(era)) ? get_raw(c, "/api/kepler") : get_raw(c, "/api/kepler"; params=["era" => String(era)])

kepler_synthesize_raw(c::ScholarClient; symbol::AbstractString="rail_pd_500hz") =
    get_raw(c, "/api/kepler/synthesize"; params=["symbol" => String(symbol)])

omni_cleanroom_raw(c::ScholarClient; family::AbstractString="") =
    isempty(String(family)) ? get_raw(c, "/api/omni") : get_raw(c, "/api/omni"; params=["family" => String(family)])

omni_compile_raw(c::ScholarClient; kernel::AbstractString="k0-fma-dot") =
    get_raw(c, "/api/omni/compile"; params=["kernel" => String(kernel)])

app_blueprint_raw(c::ScholarClient; camp::AbstractString="") =
    isempty(String(camp)) ? get_raw(c, "/api/blueprint") : get_raw(c, "/api/blueprint"; params=["camp" => String(camp)])

app_blueprint_compile_raw(c::ScholarClient; blueprint::AbstractString="b0-clinical-trial-ledger") =
    get_raw(c, "/api/blueprint/compile"; params=["blueprint" => String(blueprint)])

flight_sre_raw(c::ScholarClient; camp::AbstractString="") =
    isempty(String(camp)) ? get_raw(c, "/api/flight") : get_raw(c, "/api/flight"; params=["camp" => String(camp)])

flight_simulate_raw(c::ScholarClient; topology::AbstractString="payment-webhook-saga") =
    get_raw(c, "/api/flight/simulate"; params=["topology" => String(topology)])

surface_sync_raw(c::ScholarClient; camp::AbstractString="") =
    isempty(String(camp)) ? get_raw(c, "/api/surface") : get_raw(c, "/api/surface"; params=["camp" => String(camp)])

surface_compile_raw(c::ScholarClient; surface::AbstractString="s0-evidence-search-desk") =
    get_raw(c, "/api/surface/compile"; params=["surface" => String(surface)])

form_cleanroom_raw(c::ScholarClient) =
    get_raw(c, "/api/form")

form_verify_raw(c::ScholarClient; kernel::AbstractString="k0-fma-dot", sensor::AbstractString="INA228-DC-Shunt") =
    get_raw(c, "/api/form/verify"; params=["kernel" => String(kernel), "sensor" => String(sensor)])

hourglass_v1_raw(c::ScholarClient) =
    get_raw(c, "/api/hourglass")

hourglass_verify_raw(c::ScholarClient; kernel::AbstractString="k0-fma-dot", cut_point::Int=17) =
    get_raw(c, "/api/hourglass/verify"; params=["kernel" => String(kernel), "cut_point" => string(cut_point)])

cospan_interfaces_raw(c::ScholarClient) =
    get_raw(c, "/api/cospan")

cospan_verify_raw(c::ScholarClient; preset::AbstractString="mars-orbiter-lbfs") =
    get_raw(c, "/api/cospan/verify"; params=["preset" => String(preset)])

fabric_r1_r5_raw(c::ScholarClient) =
    get_raw(c, "/api/fabric")

fabric_verify_raw(c::ScholarClient; preset::AbstractString="rtos-1khz-servo") =
    get_raw(c, "/api/fabric/verify"; params=["preset" => String(preset)])

open_standards_raw(c::ScholarClient) =
    get_raw(c, "/api/standards")

standards_verify_raw(c::ScholarClient; preset::AbstractString="clean-jcr1-s5-arl7") =
    get_raw(c, "/api/standards/verify"; params=["preset" => String(preset)])

substrate_24_raw(c::ScholarClient) =
    get_raw(c, "/api/substrate")

substrate_verify_raw(c::ScholarClient; preset::AbstractString="clean-24of24-jouleplan-pool-mesh") =
    get_raw(c, "/api/substrate/verify"; params=["preset" => String(preset)])

liquid_silicon_raw(c::ScholarClient) =
    get_raw(c, "/api/silicon")

liquid_silicon_verify_raw(c::ScholarClient; preset::AbstractString="clean-9target-fpos-vault16-wai2") =
    get_raw(c, "/api/silicon/verify"; params=["preset" => String(preset)])

quantum_spice_raw(c::ScholarClient) =
    get_raw(c, "/api/quantum")

quantum_verify_raw(c::ScholarClient; preset::AbstractString="clean-lrat-qir-spice-trojan-moq") =
    get_raw(c, "/api/quantum/verify"; params=["preset" => String(preset)])

formulaic_dreaming_raw(c::ScholarClient) =
    get_raw(c, "/api/dreaming")

dreaming_verify_raw(c::ScholarClient; preset::AbstractString="clean-fdm6tier-pec-pauli-radhard-dma-dbsp") =
    get_raw(c, "/api/dreaming/verify"; params=["preset" => String(preset)])

ucb_bonding_raw(c::ScholarClient) =
    get_raw(c, "/api/bonding")

bonding_verify_raw(c::ScholarClient; preset::AbstractString="clean-bondword-arrive334-landauer40-accept24-qec") =
    get_raw(c, "/api/bonding/verify"; params=["preset" => String(preset)])

ucb_threebody_raw(c::ScholarClient) =
    get_raw(c, "/api/threebody")

threebody_verify_raw(c::ScholarClient; preset::AbstractString="clean-threebody-landauer-v3-weyl-perm-dct2-surf-350") =
    get_raw(c, "/api/threebody/verify"; params=["preset" => String(preset)])

ucb_lstar_raw(c::ScholarClient) =
    get_raw(c, "/api/lstar")

lstar_verify_raw(c::ScholarClient; preset::AbstractString="clean-lstar-8floors-21tracks-ruler12117-reseed-mcp-jouledb040-366") =
    get_raw(c, "/api/lstar/verify"; params=["preset" => String(preset)])

global_coverage_raw(c::ScholarClient) =
    get_raw(c, "/api/global-coverage")

global_coverage_verify_raw(c::ScholarClient; preset::AbstractString="clean-global-55lang-36doc-10ui-rtl-wcag22-4diamond-oa") =
    get_raw(c, "/api/global-coverage/verify"; params=["preset_id" => String(preset)])

ucb_liquid_raw(c::ScholarClient) =
    get_raw(c, "/api/liquid")

liquid_verify_raw(c::ScholarClient; preset::AbstractString="clean-liquid-5tier-liqb1-antihist-lstar24-clutch") =
    get_raw(c, "/api/liquid/verify"; params=["preset" => String(preset)])

ucb_treesitter_raw(c::ScholarClient) =
    get_raw(c, "/api/treesitter")

treesitter_verify_raw(c::ScholarClient; preset::AbstractString="clean-treesitter-cst6-census411-sense7-raid-lcc-fp61") =
    get_raw(c, "/api/treesitter/verify"; params=["preset" => String(preset)])

scholar_picks_raw(c::ScholarClient) =
    get_raw(c, "/api/picks")

picks_verify_raw(c::ScholarClient; preset::AbstractString="clean-hn-distinct-author-50pct-frame-truth-lock") =
    get_raw(c, "/api/picks/verify"; params=["preset_id" => String(preset)])

scientific_plates_raw(c::ScholarClient; plate_id::AbstractString="rram-40nm-landauer") =
    get_raw(c, "/api/plates"; params=["plate_id" => String(plate_id)])

native_apps_raw(c::ScholarClient) =
    get_raw(c, "/api/apps")

dial_stations_raw(c::ScholarClient; region::AbstractString="", mood::AbstractString="") =
    get_raw(c, "/api/dial"; params=filter(kv -> !isempty(kv.second), ["region" => String(region), "mood" => String(mood)]))

dial_verify_raw(c::ScholarClient; preset::AbstractString="clean-dial-36-stations-7-regions-10-moods") =
    get_raw(c, "/api/dial/verify"; params=["preset_id" => String(preset)])

end # module
