import { streamText, stepCountIs, convertToModelMessages, type UIMessage } from "ai";
import { createOpenAI } from "@ai-sdk/openai";
import { searchCommons, listCorroborated, browseEntity, listOpportunities, getIdea, listLiving } from "@/lib/commons-tool";

// Provider-agnostic: point at any OpenAI-compatible endpoint. For a fully-local,
// sovereign setup use a llama.cpp/Ollama server (e.g. PrismML Ternary Bonsai 27B).
const llm = createOpenAI({
  baseURL: process.env.LLM_BASE_URL ?? "http://localhost:8080/v1",
  apiKey: process.env.LLM_API_KEY ?? "sk-local",
});

const SYSTEM =
  "You answer questions about human-shared ideas (spoken and written), grounded in the commons. " +
  "Prefer search_commons for evidence; get_idea for one encoding unit; list_living for the newest ideas; " +
  "list_corroborated / browse_entity for concepts; list_opportunities for contested/emerging frontiers. Always retrieve BEFORE answering. " +
  "Cite seekable URLs. Weigh corroboration across independent channel owners (not speaker names). " +
  "Never assert beyond the tool results — if evidence is thin or off-topic, say so.";

export async function POST(req: Request) {
  const { messages }: { messages: UIMessage[] } = await req.json();

  const result = streamText({
    // .chat() = Chat Completions API. The default llm(model) uses the Responses
    // API, which local servers (mlx_lm.server / llama.cpp / Ollama) don't implement.
    model: llm.chat(process.env.LLM_MODEL ?? "commons"),
    system: SYSTEM,
    messages: await convertToModelMessages(messages),
    tools: {
      search_commons: searchCommons,
      list_corroborated: listCorroborated,
      browse_entity: browseEntity,
      list_opportunities: listOpportunities,
      get_idea: getIdea,
      list_living: listLiving,
    },
    stopWhen: stepCountIs(8),
  });

  return result.toUIMessageStreamResponse();
}
