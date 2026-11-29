import type { StreamEvent } from "./types.js";
/**
 * Parse a Server-Sent Events body into discrete events.
 * Spec-tolerant: ignores comments, requires `event:` + `data:` pairs.
 */
export declare function parseSse(body: string): Generator<StreamEvent>;
