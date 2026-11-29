import { tool } from "ai";
import { z } from "zod";
import { CommonsClient } from "commons-scholar";

/** Base URL of Commons Scholar (defaults to public cloud or local `commons serve`). */
const SERVE = process.env.COMMONS_SERVE ?? "https://scholar.askdavidc.ai";

const commons = new CommonsClient({ baseUrl: SERVE });

/**
 * Search the commons — grounded ideas with seekable citations.
 * Surfaces `independent_sources` (distinct channel owners) for honest corroboration.
 */
export const searchCommons = tool({
  description:
    "Search the commons (spoken and written human-shared ideas) for grounded ideas with exact quotes and " +
    "seekable citation URLs (e.g. youtube.com/watch?v=…&t=271s or a document page). Returns independent_sources " +
    "(distinct channel owners, not speaker names). Call this to ground ANY claim in real, " +
    "verifiable sources instead of guessing.",
  inputSchema: z.object({
    query: z.string().describe("what to find grounded evidence about"),
    top: z.number().int().min(1).max(20).optional().describe("max results (default 6)"),
    mode: z
      .enum(["SPECIFIC", "GLOBAL", "MULTIHOP", "VISUAL", "BRIDGE"])
      .optional()
      .describe("Adaptive-RAG override; omit to auto-route"),
  }),
  execute: async ({ query, top = 6, mode }) => {
    try {
      const res = await commons.ask(query, { top, mode });
      if (!res.hits.length && !res.answer) {
        return `No grounded evidence found for: ${query}`;
      }
      const lines: string[] = [];
      if (res.mode) lines.push(`mode ${res.mode} · ${res.mode_source}`);
      if (res.independent_sources != null) {
        lines.push(`independent_sources: ${res.independent_sources} (channel owners)`);
      }
      if (res.answer) lines.push(`Answer: ${res.answer}`);
      for (const [i, h] of res.hits.entries()) {
        const owner =
          h.channel_owner && h.channel_owner !== h.speaker
            ? ` channel=${h.channel_owner}`
            : "";
        lines.push(
          `[${i + 1}] (${h.speaker})${owner} ${h.statement}` +
            (h.quote ? ` — "${h.quote}"` : "") +
            (h.citation ? ` ${h.citation}` : ""),
        );
      }
      return lines.join("\n");
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});

/** Concepts asserted across ≥N independent channel owners. */
export const listCorroborated = tool({
  description:
    "List concepts (entities) asserted across multiple independent channel owners in the commons. " +
    "Use to find well-corroborated themes, then browse_entity for grounded moments.",
  inputSchema: z.object({
    min: z
      .number()
      .int()
      .min(2)
      .max(20)
      .optional()
      .describe("minimum independent sources (default 3)"),
    n: z.number().int().min(1).max(50).optional().describe("max rows (default 20)"),
  }),
  execute: async ({ min = 3, n = 20 }) => {
    try {
      const res = await commons.corroborated({ min, n });
      const ents = res.entities || [];
      if (!ents.length) return `No concepts with ≥${min} independent sources.`;
      return ents
        .map(
          (e, i) =>
            `[${i + 1}] ${e.label}` +
            (e.id ? ` (${e.id})` : "") +
            ` — ${e.sources} sources, ${e.mentions} mentions`,
        )
        .join("\n");
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});

/** Browse one concept's grounded moments. */
export const browseEntity = tool({
  description:
    "Browse grounded ideas (spoken or written) for one concept by stable id (wd:Q… / e:…) or label. " +
    "Each idea includes channel_owner for independent-source counting.",
  inputSchema: z.object({
    id: z.string().optional().describe("stable entity id"),
    label: z.string().optional().describe("surface label when id unknown"),
  }),
  execute: async ({ id, label }) => {
    if (!id && !label) return "Provide id or label.";
    try {
      const res = await commons.entity({ id, label });
      const lines = [
        `${res.label} (${res.id}) — independent_sources: ${res.independent_sources}`,
      ];
      for (const [i, h] of (res.ideas || []).entries()) {
        const owner = h.channel_owner ? ` channel=${h.channel_owner}` : "";
        lines.push(
          `[${i + 1}] (${h.speaker})${owner} ${h.statement}` +
            (h.citation ? ` ${h.citation}` : ""),
        );
      }
      if (lines.length === 1) lines.push("No grounded ideas for this concept.");
      return lines.join("\n");
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});

/** Frontier concepts adjacent to a topic (contested / emerging / breadth). */
export const listOpportunities = tool({
  description:
    "Find frontier / opportunity concepts adjacent to a topic in the commons. " +
    "Ranks contested (cross-owner dissent), emerging (recent thin frontier), then under-explored breadth. " +
    "Use after search_commons when the user wants open research angles.",
  inputSchema: z.object({
    query: z.string().describe("field or topic to explore"),
    n: z.number().int().min(1).max(40).optional().describe("max rows (default 12)"),
  }),
  execute: async ({ query, n = 12 }) => {
    try {
      const res = await commons.opportunities(query, { n });
      const rows = res.opportunities || [];
      if (!rows.length) return `No frontier concepts adjacent to: ${query}`;
      return rows
        .map((r, i) => {
          const flags = [
            r.contested ? "contested" : null,
            r.emerging ? "emerging" : null,
          ]
            .filter(Boolean)
            .join(",");
          return (
            `[${i + 1}] ${r.label} (${r.id}) — ${r.sources} sources` +
            (flags ? ` [${flags}]` : "") +
            ` · ${r.near_topic}× near topic`
          );
        })
        .join("\n");
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});

/** One grounded idea — the meaningful unit of encoding. */
export const getIdea = tool({
  description:
    "Fetch one grounded idea by id: statement, exact quote, seekable citation, " +
    "modality (spoken|written), channel owner, and linked concepts. The encoding unit of the commons.",
  inputSchema: z.object({
    id: z.string().describe("idea_id from a prior search hit"),
  }),
  execute: async ({ id }) => {
    try {
      const a = await commons.idea(id);
      const ents = (a.entities || []).map((e) => e.label).join(", ");
      return (
        `${a.modality} · ${a.channel_owner || "?"} · ${a.locator}\n` +
        `${a.statement}\n` +
        (a.quote ? `“${a.quote}”\n` : "") +
        (a.citation ? `${a.citation}\n` : "") +
        (ents ? `concepts: ${ents}` : "")
      );
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});

/** Newest grounded ideas — pulse of the living world of language. */
export const listLiving = tool({
  description:
    "List the newest grounded ideas in the commons (spoken and/or written). " +
    "Use to browse the living world of language without a topic query.",
  inputSchema: z.object({
    n: z.number().int().min(1).max(100).optional().describe("max ideas (default 24)"),
    modality: z.enum(["spoken", "written"]).optional(),
  }),
  execute: async ({ n = 24, modality }) => {
    try {
      const res = await commons.living({ n, modality });
      const ideas = res.ideas || [];
      if (!ideas.length) return "No grounded ideas in the commons yet.";
      return ideas
        .map(
          (a, i) =>
            `[${i + 1}] (${a.modality}) ${a.statement}` +
            (a.citation ? ` ${a.citation}` : "") +
            ` id=${a.id}`,
        )
        .join("\n");
    } catch (e) {
      return `commons error: ${e instanceof Error ? e.message : String(e)}`;
    }
  },
});
