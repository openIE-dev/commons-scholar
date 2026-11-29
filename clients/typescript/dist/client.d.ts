import type { AskOptions, AskResponse, BridgesResponse, CorroboratedResponse, EntityResponse, IdeaAtom, LivingResponse, OpportunitiesResponse, PriorArtResponse, Stats, StreamEvent } from "./types.js";
export declare const SDK_VERSION = "0.55.0";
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
    /** Direct REST webhook invocation of any of the 51 Scholar MCP tools (`POST /api/tools/invoke`). */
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
}
