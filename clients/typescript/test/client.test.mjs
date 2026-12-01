import { test } from "node:test";
import assert from "node:assert/strict";
import { CommonsClient, parseSse } from "../dist/index.js";

test("url encodes ask params", () => {
  const c = new CommonsClient({ baseUrl: "http://localhost:8788" });
  const u = c.url("/api/ask", {
    q: "motivation & mastery",
    top: 6,
    mode: "SPECIFIC",
    dense: "1",
  });
  assert.match(u, /^http:\/\/localhost:8788\/api\/ask\?/);
  const q = new URL(u);
  assert.equal(q.searchParams.get("q"), "motivation & mastery");
  assert.equal(q.searchParams.get("top"), "6");
  assert.equal(q.searchParams.get("mode"), "SPECIFIC");
});

test("parseSse yields meta token done", () => {
  const body = [
    'event: meta',
    'data: {"mode":"SPECIFIC","mode_source":"default","query":"q","hits":[]}',
    '',
    'event: token',
    'data: {"text":"hello"}',
    '',
    'event: token',
    'data: {"text":" world"}',
    '',
    'event: done',
    'data: {"ok":true}',
    '',
  ].join("\n");
  const evs = [...parseSse(body)];
  assert.equal(evs.length, 4);
  assert.equal(evs[0].event, "meta");
  assert.equal(evs[0].data.mode, "SPECIFIC");
  assert.equal(evs[1].event, "token");
  assert.equal(evs[1].data.text, "hello");
  assert.equal(evs[2].event, "token");
  assert.equal(evs[2].data.text, " world");
  assert.equal(evs[3].event, "done");
  assert.equal(evs[3].data.ok, true);
});

test("ask uses fetch mock", async () => {
  const payload = {
    mode: "SPECIFIC",
    mode_source: "override",
    query: "x",
    hits: [
      {
        idea_id: "i1",
        statement: "s",
        quote: "q",
        speaker: "sp",
        media_id: "m",
        t_start: 1,
        citation: "https://youtu.be/m?t=1s",
        score: 1,
      },
    ],
  };
  const c = new CommonsClient({
    baseUrl: "http://example.test",
    fetch: async (url) => {
      assert.match(String(url), /\/api\/ask\?/);
      return new Response(JSON.stringify(payload), {
        status: 200,
        headers: { "content-type": "application/json" },
      });
    },
  });
  const res = await c.ask("x", { mode: "SPECIFIC", top: 3, stream: false });
  assert.equal(res.hits[0].citation, "https://youtu.be/m?t=1s");
});

test("ask defaults to SSE and merges tokens into answer", async () => {
  const body = [
    'event: meta',
    'data: {"mode":"SPECIFIC","mode_source":"default","query":"x","hits":[{"idea_id":"i1","statement":"s","quote":"q","speaker":"sp","media_id":"m","t_start":1,"citation":"https://youtu.be/m?t=1s","score":1}]}',
    '',
    'event: token',
    'data: {"text":"Hello"}',
    '',
    'event: token',
    'data: {"text":" world"}',
    '',
    'event: done',
    'data: {"ok":true}',
    '',
  ].join("\n");
  const c = new CommonsClient({
    baseUrl: "http://example.test",
    fetch: async (url) => {
      assert.match(String(url), /\/api\/ask\/stream\?/);
      return new Response(body, {
        status: 200,
        headers: { "content-type": "text/event-stream" },
      });
    },
  });
  const res = await c.ask("x", { top: 3 });
  assert.equal(res.hits[0].idea_id, "i1");
  assert.equal(res.answer, "Hello world");
});

test("openapiYaml fetches YAML text", async () => {
  const c = new CommonsClient({
    baseUrl: "http://example.test",
    fetch: async (url) => {
      assert.match(String(url), /\/openapi\.yaml$/);
      return new Response("openapi: 3.1.0\n", {
        status: 200,
        headers: { "content-type": "application/yaml" },
      });
    },
  });
  const yaml = await c.openapiYaml();
  assert.match(yaml, /^openapi:/);
});

test("entityIdeas walks next_offset pages", async () => {
  const pages = {
    0: { id: "e:x", label: "x", independent_sources: 1, total: 3, offset: 0, limit: 2, next_offset: 2, ideas: [{ statement: "a" }, { statement: "b" }] },
    2: { id: "e:x", label: "x", independent_sources: 1, total: 3, offset: 2, limit: 2, next_offset: null, ideas: [{ statement: "c" }] },
  };
  const seen = [];
  const c = new CommonsClient({
    baseUrl: "http://localhost:8788",
    fetch: async (u) => {
      const url = new URL(String(u));
      seen.push(url.pathname + "?" + url.searchParams.toString());
      const off = Number(url.searchParams.get("offset"));
      return new Response(JSON.stringify(pages[off]), { status: 200, headers: { "content-type": "application/json" } });
    },
  });
  const out = [];
  for await (const i of c.entityIdeas({ label: "x", pageSize: 2 })) out.push(i.statement);
  assert.deepEqual(out, ["a", "b", "c"]);
  assert.equal(seen.length, 2);
  assert.match(seen[0], /^\/api\/entity\?/);
});

test("priorArt hits /api/prior-art", async () => {
  let path = "";
  const c = new CommonsClient({
    baseUrl: "http://localhost:8788",
    fetch: async (u) => {
      const url = new URL(String(u));
      path = url.pathname;
      assert.equal(url.searchParams.get("q"), "attention");
      return new Response(JSON.stringify({ query: "attention", count: 0, earliest: null, disclosures: [] }), { status: 200, headers: { "content-type": "application/json" } });
    },
  });
  const r = await c.priorArt("attention", { n: 5 });
  assert.equal(path, "/api/prior-art");
  assert.equal(r.earliest, null);
});

test("v41 protocol bridges (OpenAI /v1, A2A, ACP, L0, Toolpacks, Reference) route cleanly", async () => {
  const calls = [];
  const c = new CommonsClient({
    baseUrl: "http://localhost:8788",
    fetch: async (u, init) => {
      const url = new URL(String(u));
      calls.push({ method: init?.method || "GET", path: url.pathname + url.search });
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { "content-type": "application/json" },
      });
    },
  });
  await c.l0Context("checked_sub");
  await c.chatCompletions("Verify Landauer");
  await c.a2aSend("Audit C2PA", { skillId: "post_transcript_multimodal_video_and_l0_moat" });
  await c.acpRun("Compose SEIHR");
  await c.toolpack("openai");
  await c.omniVideoAlign("rram");
  await c.scholarBenchLeaderboard("Landauer");
  await c.waldenLineage("zenodo");
  await c.sdkRegistry();
  assert.deepEqual(
    calls.map((x) => `${x.method} ${x.path}`),
    [
      "GET /api/ecosystem/agent-context?task=checked_sub",
      "POST /v1/chat/completions",
      "POST /a2a",
      "POST /acp/runs",
      "GET /api/tools/openai.json",
      "GET /api/reference/omni-video-align?q=rram",
      "GET /api/reference/scholar-bench?mode=leaderboard&q=Landauer",
      "GET /api/reference/walden-lineage?q=zenodo",
      "GET /api/reference/sdk-registry",
    ],
  );
});

test("default fetch preserves globalThis receiver for browser Window.fetch WebIDL brand check", async () => {
  const origFetch = globalThis.fetch;
  try {
    globalThis.fetch = async function strictBrowserFetch(url) {
      if (this !== globalThis) {
        throw new TypeError("Failed to execute 'fetch' on 'Window': Illegal invocation");
      }
      assert.match(String(url), /\/api\/stats$/);
      return new Response(JSON.stringify({ ideas: 243361 }), {
        status: 200,
        headers: { "content-type": "application/json" },
      });
    };
    const c = new CommonsClient({ baseUrl: "https://scholar.askdavidc.ai" });
    const s = await c.stats();
    assert.equal(s.ideas, 243361);
  } finally {
    globalThis.fetch = origFetch;
  }
});


test("distinctionReceipt and pricePerDistinction hit /api/distinction-receipt with top=8 default", async () => {
  const seen = [];
  const c = new CommonsClient({
    baseUrl: "http://localhost:8788",
    fetch: async (u) => {
      const url = new URL(String(u));
      seen.push(url.pathname + "?" + url.searchParams.toString());
      return new Response(
        JSON.stringify({
          ok: true,
          cose_sign1_hex: "d284",
          verifying_key_hex: "aa".repeat(32),
          kid: "ed25519:test",
          receipt: {
            jc_receipt: "scholar-jouledb-ppd/1",
            provenance_label: "Signed Provenance · Self-Checked",
            query: url.searchParams.get("q"),
            non_arbiter: true,
            unmetered: true,
          },
        }),
        { status: 200, headers: { "content-type": "application/json" } },
      );
    },
  });
  const r1 = await c.distinctionReceipt("Landauer limit");
  const r2 = await c.pricePerDistinction("Landauer limit", { top: 12 });
  assert.equal(r1.receipt.jc_receipt, "scholar-jouledb-ppd/1");
  assert.equal(r2.receipt.non_arbiter, true);
  assert.deepEqual(seen, [
    "/api/distinction-receipt?q=Landauer+limit&top=8",
    "/api/distinction-receipt?q=Landauer+limit&top=12",
  ]);
});
