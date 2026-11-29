import { defineAgent } from "eve";

/**
 * Media Fact-Checker — grounds every judgment in the `commons` MCP server.
 *
 * The agent itself carries NO knowledge; all evidence comes from the commons
 * tools (see ../mcp.json and ./instructions.md). Pick any model — the agent is
 * provider-agnostic. For a fully-local, sovereign setup, point your gateway at
 * a llama.cpp/Ollama endpoint (e.g. PrismML Ternary Bonsai 27B).
 */
export default defineAgent({
  // Swap freely — e.g. "anthropic/claude-sonnet-5", or a local OpenAI-compatible
  // endpoint via your AI gateway.
  model: "anthropic/claude-sonnet-5",
});
