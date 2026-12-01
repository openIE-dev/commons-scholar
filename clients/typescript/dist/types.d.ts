/** Adaptive-RAG mode. Omit / undefined on ask → server auto-routes. */
export type Mode = "SPECIFIC" | "GLOBAL" | "MULTIHOP" | "VISUAL" | "BRIDGE";
export type ModeSource = "override" | "heuristic" | "default" | string;
export interface Hit {
    idea_id: string;
    statement: string;
    quote: string;
    speaker: string;
    media_id: string;
    t_start: number;
    /** Seekable citation URL (YouTube `?t=`, archive, document `#page=`). */
    citation: string;
    score: number;
    /** Uploader else media id — keys independent sources. */
    channel_owner?: string;
    /** How humans shared this idea. */
    modality?: "spoken" | "written" | string;
}
export interface BridgeHit {
    a: string;
    b: string;
    score: number;
    length: number;
    via: string[];
    owners: string[];
}
export interface CommunityHit {
    id: number;
    sources: number;
    size: number;
    entities: string[];
    theme?: string;
    summary?: string;
}
/** Shared AskResponse — same JSON as MCP / topcoat / `commons ask --format json`. */
export interface AskResponse {
    mode: Mode;
    mode_source: ModeSource;
    query: string;
    hits: Hit[];
    notice?: string;
    answer?: string;
    trace?: string[];
    bridges?: BridgeHit[];
    communities?: CommunityHit[];
    /** Distinct channel owners across hits. */
    independent_sources?: number;
    /** Hits include both spoken and written modalities. */
    cross_modal?: boolean;
}
export interface AskOptions {
    /** Max hits (server clamps). Default 8. */
    top?: number;
    /** Override Adaptive-RAG routing. */
    mode?: Mode;
    /** Dense retrieval when the server loaded an embedder. */
    dense?: boolean;
    /** Cross-encoder rerank when available. */
    rerank?: boolean;
    /** LLM synthesis on buffered `/api/ask` when available. Ignored when streaming. */
    synth?: boolean;
    /**
     * Default `true`: use `/api/ask/stream` (meta → tokens → done) and merge
     * the streamed answer into AskResponse. Set `false` for one-shot JSON.
     */
    stream?: boolean;
    signal?: AbortSignal;
}
export interface Stats {
    media: number;
    ideas: number;
    /** Ideas whose media is spoken (AV). */
    spoken_ideas: number;
    /** Ideas whose media is written (Document). */
    written_ideas: number;
    entities: number;
    mentions: number;
    smart: boolean;
    /** HyperDB GENERATION sentinel when the server exposes live reload. */
    generation?: number;
}
export interface CorroboratedEntity {
    /** Stable entity id when the server provides it. */
    id?: string;
    label: string;
    /** Distinct channel owners (uploader, else media id). */
    sources: number;
    mentions: number;
}
export interface CorroboratedResponse {
    min: number;
    entities: CorroboratedEntity[];
}
export interface BridgeRow {
    a: string;
    b: string;
    via: string[];
    score: number;
    owners: number;
    hops: number;
}
export interface BridgesResponse {
    bridges?: BridgeRow[];
    embedder?: string;
    ranking?: "semantic" | "mock" | string;
    status?: string;
    error?: string;
}
export type StreamEventName = "meta" | "token" | "done";
export type StreamEvent = {
    event: "meta";
    data: AskResponse;
} | {
    event: "token";
    data: {
        text: string;
    };
} | {
    event: "done";
    data: {
        ok: boolean;
    };
} | {
    event: string;
    data: unknown;
};
export interface EntityIdea {
    idea_id?: string;
    speaker: string;
    channel_owner?: string;
    statement: string;
    quote?: string;
    citation: string;
    media_id: string;
    t_start: number;
    date?: string;
    lang?: string;
    modality?: "spoken" | "written" | string;
}
export interface RelatedEntity {
    id: string;
    label: string;
    count: number;
}
export interface EntityResponse {
    id: string;
    label: string;
    aliases?: string[];
    independent_sources: number;
    emerging?: boolean;
    contested?: boolean;
    newest_year?: number | null;
    years?: number[];
    spoken?: boolean;
    written?: boolean;
    cross_modal?: boolean;
    related?: RelatedEntity[];
    /** All grounded ideas for this concept (paging). */
    total?: number;
    offset?: number;
    limit?: number;
    /** Offset of the next page, or null on the last page. */
    next_offset?: number | null;
    ideas: EntityIdea[];
}
export interface Disclosure {
    /** YYYY-MM-DD (or coarser); null when undated. */
    date: string | null;
    statement: string;
    quote: string;
    speaker: string;
    title: string;
    channel_owner: string;
    modality: "spoken" | "written" | string;
    lang: string;
    /** Seekable deep link to the moment. */
    citation: string;
    locator: string;
    idea_id: string;
    /** `/idea?id=…` HTML permalink on commons serve. */
    permalink: string;
}
export interface PriorArtResponse {
    query: string;
    count: number;
    /** First dated disclosure (priority-date candidate), or null. */
    earliest: Disclosure | null;
    disclosures: Disclosure[];
}
export interface OpportunityRow {
    id: string;
    label: string;
    near_topic: number;
    sources: number;
    emerging: boolean;
    contested: boolean;
    newest_year?: number;
}
export interface OpportunitiesResponse {
    query: string;
    opportunities: OpportunityRow[];
}
export interface IdeaAtomEntity {
    id: string;
    label: string;
}
/** Meaningful unit of encoding — one grounded idea (spoken or written). */
export interface IdeaAtom {
    id: string;
    statement: string;
    quote: string;
    speaker?: string | null;
    channel_owner: string;
    media_id: string;
    modality: "spoken" | "written" | string;
    media_kind: "av" | "document" | string;
    platform: string;
    title?: string | null;
    date?: string | null;
    lang?: string | null;
    citation: string;
    locator: string;
    t_start: number;
    source: string;
    entities: IdeaAtomEntity[];
}
export interface LivingResponse {
    ideas: IdeaAtom[];
    n: number;
    modality?: string | null;
}
export interface DistinctionReceiptOptions {
    /** Max distinguished claim states (1-32, default 8). */
    top?: number;
    signal?: AbortSignal;
}
/** Cross-repo JCR-1 `scholar-jouledb-ppd/1` COSE_Sign1 receipt payload. */
export interface PricePerDistinctionReceipt {
    jc_receipt: string;
    query: string;
    tx_time: string;
    basin_id: string;
    attractor_kind?: string;
    claim_root_hex?: string;
    ledger_root_hex?: string;
    candidates_probed: number;
    states_distinguished: number;
    contradictions_surfaced: number;
    retracted_count: number;
    hologram_bytes: number;
    codebook_bytes: number;
    non_arbiter: boolean;
    unmetered: boolean;
    measured_pj?: number | null;
    reported_pj?: number | null;
    est_pj?: number | null;
    measured_j?: number | null;
    reported_j?: number | null;
    est_j?: number | null;
    reported_uj_per_distinction?: number | null;
    est_uj_per_distinction?: number | null;
    sensor?: string | null;
    provenance_label: string;
}
export interface DistinctionReceiptResponse {
    ok: boolean;
    receipt: PricePerDistinctionReceipt;
    cose_sign1_hex: string;
    verifying_key_hex: string;
    kid: string;
    distinctions?: Array<Record<string, unknown>>;
    contradictions?: Array<Record<string, unknown>>;
    [key: string]: unknown;
}
export interface SweSweepFileInput {
    path: string;
    content: string;
}
export interface CodingNucleusOptions {
    stratum?: string;
    full?: boolean;
    signal?: AbortSignal;
}
