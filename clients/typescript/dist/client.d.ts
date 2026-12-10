import type { AskOptions, AskResponse, BridgesResponse, CorroboratedResponse, DistinctionReceiptOptions, DistinctionReceiptResponse, EntityResponse, IdeaAtom, LivingResponse, OpportunitiesResponse, PriorArtResponse, Stats, StreamEvent } from "./types.js";
export declare const SDK_VERSION = "0.73.0";
export interface CommonsClientOptions {
    /** Base URL of `commons serve`, e.g. `http://localhost:8788`. */
    baseUrl: string;
    /** Optional fetch override (tests / custom agents). */
    fetch?: typeof fetch;
}
export declare class CommonsError extends Error {
    readonly status: number;
    readonly body: string;
    constructor(status: number, body: string);
}
/** Typed client for the commons HTTP API (see `/openapi.yaml`). */
export declare class CommonsClient {
    readonly baseUrl: string;
    private readonly fetchImpl;
    constructor(opts: CommonsClientOptions);
    /** Build a GET URL with query params (exported for unit tests). */
    url(path: string, params: Record<string, string | number | undefined>): string;
    private getJson;
    private postJson;
    stats(signal?: AbortSignal): Promise<Stats>;
    /**
     * Ask the commons. **Streaming is the default** (`stream: true`): hits arrive
     * in the `meta` event and the answer is collected from `token` events.
     * Pass `{ stream: false }` for a single buffered `/api/ask` JSON response.
     */
    ask(query: string, opts?: AskOptions): Promise<AskResponse>;
    /**
     * SSE ask: yields `meta` (AskResponse), then `token` chunks, then `done`.
     * Buffers the full stream (commons serve is one-shot tiny_http), then yields.
     */
    askStream(query: string, opts?: AskOptions): AsyncGenerator<StreamEvent>;
    /** Collect tokens from {@link askStream} into one answer string (+ meta). */
    askStreamCollect(query: string, opts?: AskOptions): Promise<{
        meta: AskResponse | null;
        answer: string;
    }>;
    corroborated(opts?: {
        min?: number;
        n?: number;
        signal?: AbortSignal;
    }): Promise<CorroboratedResponse>;
    bridges(signal?: AbortSignal): Promise<BridgesResponse>;
    /** Browse one concept by stable `id` or surface `label`. Paged: follow `next_offset`. */
    entity(opts: {
        id?: string;
        label?: string;
        offset?: number;
        limit?: number;
        signal?: AbortSignal;
    }): Promise<EntityResponse>;
    /** Every grounded idea for a concept, walking `next_offset` pages. */
    entityIdeas(opts: {
        id?: string;
        label?: string;
        pageSize?: number;
        signal?: AbortSignal;
    }): AsyncGenerator<EntityResponse["ideas"][number]>;
    /** When was an idea first disclosed publicly — chronological (`GET /api/prior-art`). */
    priorArt(query: string, opts?: {
        n?: number;
        signal?: AbortSignal;
    }): Promise<PriorArtResponse>;
    /** Frontier concepts adjacent to a topic (contested / emerging / breadth). */
    opportunities(query: string, opts?: {
        n?: number;
        top?: number;
        signal?: AbortSignal;
    }): Promise<OpportunitiesResponse>;
    /** One grounded idea — the encoding unit (`GET /api/idea`). */
    idea(id: string, opts?: {
        signal?: AbortSignal;
    }): Promise<IdeaAtom>;
    /** Newest ideas in the commons (`GET /api/living`). */
    living(opts?: {
        n?: number;
        modality?: "spoken" | "written";
        signal?: AbortSignal;
    }): Promise<LivingResponse>;
    /** Fetch the live OpenAPI document (`GET /openapi.yaml`). */
    openapiYaml(signal?: AbortSignal): Promise<string>;
    /** Sub-ms shared L0 competence crystals & negative-space dead-end guardrails (`GET /api/ecosystem/agent-context`). */
    l0Context(task: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Zero-rewrite OpenAI-compatible chat completion (`POST /v1/chat/completions`). */
    chatCompletions(promptOrMessages: string | Array<{
        role: string;
        content: string;
    }>, opts?: {
        model?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Deterministic 384-D OpenAI-compatible embeddings (`POST /v1/embeddings`). */
    embeddings(input: string | string[], opts?: {
        model?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Google / Linux Foundation A2A 1.0 task execution (`POST /a2a` `message/send`). */
    a2aSend(text: string, opts?: {
        skillId?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Linux Foundation REST Agent Communication Protocol (`POST /acp/runs`). */
    acpRun(prompt: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch ready-to-pass function-calling tool schemas (`openai` | `anthropic` | `gemini`). */
    toolpack(provider?: "openai" | "anthropic" | "gemini", signal?: AbortSignal): Promise<unknown>;
    /** Direct REST webhook invocation of any of the 59 Scholar MCP tools (`POST /api/tools/invoke`). */
    invokeTool(name: string, args?: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Query or POST to any `/api/reference/<slug>` solver, forge, ontology, or multimodal video engine. */
    reference<T = Record<string, unknown>>(slug: string, opts?: {
        q?: string;
        body?: unknown;
        signal?: AbortSignal;
    }): Promise<T>;
    ontologySpine(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    cospanOde(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    videoHubIngest(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    omniVideoAlign(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    c2paProvenance(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    videoMoatEconomics(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    trainingCommons(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    scalingPruning(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    federatedSuperlearner(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    tufazipCodec(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    compressionBenchmark(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    wai1TufaArchive(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    multimodalMdlScheduler(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    scholarBench(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    scholarBenchLeaderboard(q?: string): Promise<Record<string, unknown>>;
    waldenLineage(q?: string, body?: unknown): Promise<Record<string, unknown>>;
    sdkRegistry(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Audit a `.bib` BibTeX string, DOI list, or structured `{ refs, claims, artifact_name }` payload (`POST /api/truth-lock/audit`). */
    truthLockAudit(refsOrPayload: string | {
        refs?: string | string[];
        claims?: string[];
        artifact_name?: string;
        q?: string;
    }, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Search local + OpenAlex CC0 scholarly works (`GET /api/works`). */
    works(query: string, opts?: {
        partner?: boolean;
        n?: number;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** List all 8 Scholar Ecosystem Channels (`GET /api/channels`). */
    channels(opts?: {
        q?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Fetch one ecosystem channel (`science`, `patents`, `math`, `biology`, `chemistry`, `stem`, `art`, `radio-tv`). */
    channel(slug: string, opts?: {
        q?: string;
        limit?: number;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Fetch Watch/Listen stage metadata, timestamped claims & 32-bin Epistemic Danmaku curve (`GET /api/watch`). */
    watch(opts: {
        mediaId?: string;
        url?: string;
        channel?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Mint a Scholar x JouleDB Price-Per-Distinction receipt (`GET /api/jouledb/distinction`). */
    jouledbDistinction(query: string, opts?: {
        top?: number;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Fetch cross-repo JCR-1 COSE_Sign1 Price-Per-Distinction receipt (`GET /api/distinction-receipt`). */
    distinctionReceipt(query: string, opts?: DistinctionReceiptOptions): Promise<DistinctionReceiptResponse>;
    /** Alias for distinctionReceipt (`scholar_price_per_distinction` -> `GET /api/distinction-receipt`). */
    pricePerDistinction(query: string, opts?: DistinctionReceiptOptions): Promise<DistinctionReceiptResponse>;
    /** Snake_case alias for pricePerDistinction (`GET /api/distinction-receipt`). */
    price_per_distinction(query: string, top?: number, signal?: AbortSignal): Promise<DistinctionReceiptResponse>;
    /** Inspect 10,240-bit Amorphic VSA hologram & 37-attractor basin (`GET /api/jouledb/amorphic`). */
    jouledbAmorphic(query?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Map OpenIE Research Radio, TV & Bilibili seams (`GET /api/jouledb/seams`). */
    jouledbSeams(seam?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Audit the persistent Merkle Joule Ledger (`GET /api/jouledb/ledger`). */
    jouledbLedger(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Inspect cryptographic Ed25519 handle lock & BLAKE3 audit root (`GET /api/identity/<handle>`). */
    identity(handle: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Claim a zero-password Ed25519 @handle (`POST /api/identity/claim`). */
    claimIdentity(body: {
        handle: string;
        pubkey_hex: string;
        sig_hex: string;
        display_name?: string;
    }, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** List interactive Science/Math/Bio/Chem/Patent/Art capsules (`GET /api/capsules`). */
    capsules(opts?: {
        ecosystem?: string;
        handle?: string;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Fetch creator or lab channel JSON (`GET /api/u/<handle>`). */
    creatorChannel(handle: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch signed §102 defensive prior-art disclosure JSON (`GET /api/disclosure/<cid>`). */
    disclosure(cid: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Deploy an opaque-origin CSP-sandboxed interactive HTML5/Wasm capsule (`POST /api/publish/capsule`). */
    publishCapsule(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Deposit a signed §102 defensive prior-art disclosure (`POST /api/publish/disclosure`). */
    publishDisclosure(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Deploy a Podcast RSS or lecture media stream (`POST /api/publish/feed`). */
    publishFeed(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch the 64-element Minimum Basis Nucleus (`N64`) catalog & Crucible summary (`GET /api/nucleus`). */
    codingNucleus(opts?: {
        stratum?: string;
        full?: boolean;
        signal?: AbortSignal;
    }): Promise<Record<string, unknown>>;
    /** Snake_case alias for codingNucleus (`GET /api/nucleus`). */
    coding_nucleus(stratum?: string, full?: boolean, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Decompose source code into its 64-bit `NucleusFootprint(u64)` & JouleDB receipt (`POST /api/nucleus/decompose`). */
    nucleusDecompose(code: string, lang?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Run unprompted multi-file `SWE-sweep` defect discovery (`POST /api/nucleus/sweep`). */
    nucleusSweep(files: Array<{
        path: string;
        content: string;
    }>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Run unprompted `SWE-sweep` + Copy-on-Write (`CoW`) auto-repair (`POST /api/nucleus/repair`). */
    nucleusRepair(files: Array<{
        path: string;
        content: string;
    }>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Lift legacy `COBOL`, `Fortran`, `C89`, or `PL/SQL` source to `N64` `Form` + safe Rust (`POST /api/nucleus/legacy-lift`). */
    legacyLift(code: string, dialect?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 8-Station Gate-First Software Factory catalog & `SAP-F1..SAP-F8` falsifier ledger (`GET /api/factory`). */
    softwareFactory(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Execute closed-loop Research-Search-Coding Triad (`POST /api/factory/run`). */
    softwareFactoryRun(body: {
        spec?: string;
        code?: string;
        dialect?: string;
        files?: Array<{
            path: string;
            content: string;
        }>;
    }, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 22-system Post-Git & Game-VCS audit catalog & `ucb-vcs` scorecard (`GET /api/vcs`). */
    postGitVcs(tribe?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Simulate `OFPN` Prolly-Merkle merge vs. `Git diff3`, `48 B FastCDC` obliteration & `Lore` Gatekeeper (`POST /api/vcs/simulate`). */
    postGitVcsSimulate(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 12-system Non-LLM synthesis landscape & `ucb-kepler` scorecard (`GET /api/kepler`). */
    keplerZeroLlm(era?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Synthesize verified Rust/Python/C99 + 4 KB SECDED `LUT6` circuit with 0 LLM tokens (`POST /api/kepler/synthesize`). */
    keplerSynthesize(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 22 compute fabrics, 48 unsiloed languages & Cleanroom SOC2 catalog (`GET /api/omni`). */
    omniCleanroom(family?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Compile & silicon-emulate an N64 kernel across ARM64, x86-64 & RV64IM (`POST /api/omni/compile`). */
    omniCompile(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 24 software ecosystems & 4 canonical 5-plane certified app blueprints (`GET /api/blueprint`). */
    appBlueprint(camp?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify all 5 planes & eject zero-lock-in SQL+RLS, Rust, TypeScript & Python (`POST /api/blueprint/compile`). */
    appBlueprintCompile(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 18 audited DST, formal policy & autonomous SRE platforms (`GET /api/flight`). */
    flightSre(camp?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Run seeded VOPR cluster simulation, ddmin shrinking & Zero-Token SRE self-healing (`POST /api/flight/simulate`). */
    flightSimulate(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch 18 audited Design-to-Code, accessibility, local-first sync & supply-chain platforms (`GET /api/surface`). */
    surfaceSync(camp?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify WCAG 2.2 AA, anti-slop hierarchy, RLS sync shapes & supply chain, and eject 4 UI stacks (`POST /api/surface/compile`). */
    surfaceCompile(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch Coalgebraic Form, 855 Linguist targets, 270 Constellation grammars, 6 predicted fabric dialects & Cleanroom scorecard (`GET /api/form`). */
    formCleanroom(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify lossless SHA-256 Form capsule, 4-ISA + Wasm32 RCE-Compile normal form, and cleanroom-receipt/1 + shunt meter gate (`POST /api/form/verify`). */
    formVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch Hourglass v1.0.0 scorecard, 6 Wave-9 Lean 4.36 kernels, 5 sovereign targets (+WGSL) & 182-row R-GATE matrix (`GET /api/hourglass`). */
    hourglassV1(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify zero-axiom Lean 4.36 extraction, WebGPU WGSL W-GRP-1..3 shader, 4,352-bit Kulisch superaccumulator, Cinder SLS & cleanroom-receipt/1 seal (`POST /api/hourglass/verify`). */
    hourglassVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.1.0 Cospan Interfaces scorecard, 7-entry interface economics ledger, N=64 MDL optimality & Lux A2UI catalog (`GET /api/cospan`). */
    cospanInterfaces(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify SI dimensional cospan port handoffs, Vest non-malleable wire combinators, WIT linear handles, JouleContract v0.8.0, WCA/AP2/x402 & Lux A2UI (`POST /api/cospan/verify`). */
    cospanVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.2.0 R1-R5 Fabric Utilization scorecard, 22 fabrics, Jetson Thor TI INA3221 shunt receipts & Lean 4.36 N=64 MDL proof summary (`GET /api/fabric`). */
    fabricR1R5(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify R1-R5 RTOS/SDF/cache/ISO-15066 safety, HierFormJepa R-PROPOSER airlock, edit-time LSP, Cleanroom R-PRICE-1 & Lean 4.36 N=64 MDL proof (`POST /api/fabric/verify`). */
    fabricVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.3.0 Open-Standards catalog (`GET /api/standards`). */
    openStandards(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify JouleSpec v0.3, JCP v0.3, Sandbox v0.1 C16, ARL v1.4 Fisher-Holm, SATB & WebDSA v0.1 (`POST /api/standards/verify`). */
    standardsVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.4.0 24/24 Open-Standards closure catalog (`GET /api/substrate`). */
    substrate24(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify JoulePlan v0.1, Pool/Mesh, JouleTable/Sense, Cleanroom Plant2 & Task Satiation (`POST /api/substrate/verify`). */
    substrateVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.5.0 20-crate Liquid Silicon, fpos, VAULT16, CAD/MathGround & WAI2 catalog (`GET /api/silicon`). */
    liquidSilicon(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify fpos Derive, Phase-6 Liquid Silicon, VAULT16/MLT1, CAD/SKY130 & WAI2 (`POST /api/silicon/verify`). */
    liquidSiliconVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.6.0 21-crate Quantum LRAT, Post-Layout SPICE, QF_BV/Xylo, MoQ & 302-grammar catalog (`GET /api/quantum`). */
    quantumSpice(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify wai-quantum DEM/LRAT & QIR PPM, Post-Layout 46,918-MOSFET SPICE, QF_BV/Xylo & MoQ/MIH (`POST /api/quantum/verify`). */
    quantumVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.7.0 22-crate Formulaic Dreaming, Dynamic PEC/Pauli, Space Rad-Hard/DMA, DBSP & 318-grammar catalog (`GET /api/dreaming`). */
    formulaicDreaming(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify Study #33 FDM-6TIER-v1, Dynamic PEC/Pauli, 12T DICE/TMR/DMA & DBSP/PLZ22 (`POST /api/dreaming/verify`). */
    dreamingVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v1.9.0 / HANDOFF v1.8.0 23-crate BondWord(u32), ucb-arrive, Landauer-40, Landed(m, L) & Quotient QEC catalog (`GET /api/bonding`). */
    ucbBonding(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify 4-bond molecule DAG, homomorphic Landed(m, L) surface round-trip, non-mixed shunt receipts & bb:144 QEC (`POST /api/bonding/verify`). */
    bondingVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v2.0.0 24-crate Three-Body Solution, Landauer v3 (selected23), Felleisen, Perm-CSS, Weyl/Boson, picture-dct/2 & SuRF catalog (`GET /api/threebody`). */
    ucbThreebody(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify UCB v2.0.0 Three-Body scorecard, CallTargetSemanticResolver, from_dem parity/L0 gate, picture-dct/2 & SuRF (`POST /api/threebody/verify`). */
    threebodyVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v2.1.0 25-crate Formulaic Language Ideal (candidate L*_phi across 8 floors), 21-track IDL-F1..F12 & 12,117-language differential ruler catalog (`GET /api/lstar`). */
    ucbLstar(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify UCB v2.1.0 Formulaic Language Ideal scorecard, floor/primitive inspector, MCP O_NOFOLLOW root-handle confinement & FastLanes-1024 (`POST /api/lstar/verify`). */
    lstarVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch Global 360° SOTA Coverage (55 languages, 36 OA sweep languages, 4 Diamond-OA connectors, 10 UI locales + RTL) (`GET /api/global-coverage`). */
    globalCoverage(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify multi-script Unicode/CJK/Thai/Indic/Arabic bigram BM25, RTL zero-overflow & 8 global connectors (`POST /api/global-coverage/verify`). */
    globalCoverageVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v2.2.0 Liquid Language (.liq), 64B LIQB1, Executable L*_phi Compiler & Warehouse Clutch catalog (`GET /api/liquid`). */
    ucbLiquid(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Compile & verify 5-tier .liq scores -> 64B LIQB1 and affine L*_phi -> C99 (`POST /api/liquid/verify`). */
    liquidVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch UCB v2.3.0 C Tree-Sitter CST (6 linked C grammars, 411 census), @sense 7-carrier channels & Computational RAID catalog (`GET /api/treesitter`). */
    ucbTreesitter(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Parse concrete source via C Tree-Sitter CST, lower @sense .liq scores & verify Fp61 + LCC K=4,N=8 RAID (`POST /api/treesitter/verify`). */
    treesitterVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch HN Discourse Picks with Sybil-resistant distinct-author ranking & neutral 50% frames (`GET /api/picks`). */
    scholarPicks(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify HN Discourse Picks distinct-author deduplication & truth.lock screening (`POST /api/picks/verify`). */
    picksVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch scholar-plate/1 4-layer scientific scrollytelling catalog (`GET /api/plates`). */
    scientificPlates(plateId?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Fetch Dedicated Native App manifest across all 6 device classes (`GET /api/apps`). */
    nativeApps(signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Tune the 36-station Global Dial. FM radio & ethnomusicology directory (`GET /api/dial`). */
    dialStations(region?: string, mood?: string, signal?: AbortSignal): Promise<Record<string, unknown>>;
    /** Verify Global Dial. FM coverage & creator-play preservation (`POST /api/dial/verify`). */
    dialVerify(body: Record<string, unknown>, signal?: AbortSignal): Promise<Record<string, unknown>>;
}
