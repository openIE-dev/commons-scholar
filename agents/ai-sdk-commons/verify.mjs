// Runnable proof: a Vercel AI SDK agent that tool-calls the commons and grounds
// its answer. No browser needed. Requires:
//   - `commons serve --db <store> --port 8788`   (the Rust engine)
//   - an OpenAI-compatible LLM at LLM_BASE_URL     (e.g. `llama-server ... --jinja`)
//   - npm install (pulls commons-scholar from ../../clients/typescript or https://scholar.askdavidc.ai/npm)
// Run: node verify.mjs
import { generateText, tool, stepCountIs } from "ai";
import { createOpenAI } from "@ai-sdk/openai";
import { z } from "zod";
import { CommonsClient } from "commons-scholar";

const SERVE = process.env.COMMONS_SERVE ?? "https://scholar.askdavidc.ai";
const commons = new CommonsClient({ baseUrl: SERVE });
const llm = createOpenAI({
  baseURL: process.env.LLM_BASE_URL ?? "http://localhost:8080/v1",
  apiKey: process.env.LLM_API_KEY ?? "sk-local",
});

const search_commons = tool({
  description:
    "Search the commons (spoken and written) for grounded ideas with exact quotes and seekable citation URLs.",
  inputSchema: z.object({
    query: z.string(),
    top: z.number().optional(),
    mode: z.enum(["SPECIFIC", "GLOBAL", "MULTIHOP", "VISUAL", "BRIDGE"]).optional(),
  }),
  execute: async ({ query, top = 6, mode }) => {
    const res = await commons.ask(query, { top, mode });
    if (!res.hits.length && !res.answer) return `No grounded evidence found for: ${query}`;
    const lines = [];
    if (res.independent_sources != null) {
      lines.push(`independent_sources: ${res.independent_sources}`);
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
  },
});


// Phase 2 API smoke (no LLM): corroborated + entity via the shared client.
try {
  const corr = await commons.corroborated({ min: 2, n: 3 });
  console.log(
    "corroborated:",
    (corr.entities || []).map((e) => `${e.label}${e.id ? ` [${e.id}]` : ""} (${e.sources})`).join("; ") || "(none)",
  );
  const first = (corr.entities || [])[0];
  if (first?.id || first?.label) {
    const ent = await commons.entity({ id: first.id, label: first.id ? undefined : first.label });
    console.log(
      `entity ${ent.label}: ${ent.independent_sources} independent sources, ${ent.ideas?.length || 0} ideas`,
    );
  }
} catch (e) {
  console.warn("Phase 2 API smoke skipped:", e instanceof Error ? e.message : e);
}

const r = await generateText({
  // .chat() = Chat Completions API. The default llm(model) uses the Responses API,
  // which local servers (mlx_lm.server / llama.cpp / Ollama) don't implement.
  model: llm.chat(process.env.LLM_MODEL ?? "commons"),
  tools: { search_commons },
  stopWhen: stepCountIs(5),
  system:
    "Answer using ONLY the search_commons tool for evidence. Call it first, then answer in a few sentences with the seekable citation URLs. Never assert beyond the tool results.",
  prompt: "Do financial rewards help or hurt performance on creative problem-solving? Ground your answer.",
});

console.log("answer:\n" + r.text);
console.log("\ntool calls:", r.steps.flatMap((s) => (s.toolCalls || []).map((t) => t.toolName)));
