"use client";

import { useChat } from "@ai-sdk/react";
import { useState } from "react";

export default function Page() {
  const { messages, sendMessage, status } = useChat();
  const [input, setInput] = useState("");

  return (
    <main style={{ maxWidth: 760, margin: "0 auto", padding: 24, fontFamily: "system-ui" }}>
      <h1 style={{ fontWeight: 650 }}>
        the commons<span style={{ color: "#cfaa5b" }}>.</span> — ask, grounded
      </h1>
      <p style={{ color: "#8b93a1", fontSize: 13 }}>
        Every answer is grounded in the commons (spoken and written ideas) via{" "}
        <code>search_commons</code>. Each claim links to a seekable encoding unit.
      </p>

      <div style={{ display: "flex", flexDirection: "column", gap: 12, margin: "20px 0" }}>
        {messages.map((m) => (
          <div key={m.id} style={{ padding: "10px 14px", borderRadius: 10, background: m.role === "user" ? "#171a1f" : "#12151a", border: "1px solid #262b33" }}>
            <div style={{ color: m.role === "user" ? "#46e0c0" : "#cfaa5b", fontSize: 12, marginBottom: 4 }}>
              {m.role}
            </div>
            {m.parts.map((part, i) => {
              if (part.type === "text") return <div key={i} style={{ whiteSpace: "pre-wrap" }}>{part.text}</div>;
              if (part.type === "tool-search_commons")
                return <div key={i} style={{ color: "#8b93a1", fontSize: 12 }}>🔎 searched the commons…</div>;
              return null;
            })}
          </div>
        ))}
      </div>

      <form
        onSubmit={(e) => {
          e.preventDefault();
          if (!input.trim()) return;
          sendMessage({ text: input });
          setInput("");
        }}
        style={{ display: "flex", gap: 8 }}
      >
        <input
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Ask the commons — e.g. do rewards help creative work?"
          style={{ flex: 1, padding: "12px 14px", borderRadius: 10, border: "1px solid #262b33", background: "#171a1f", color: "#e7e9ee" }}
        />
        <button disabled={status !== "ready"} style={{ padding: "0 20px", borderRadius: 10, border: 0, background: "#cfaa5b", color: "#1a1400", fontWeight: 600 }}>
          Ask
        </button>
      </form>
    </main>
  );
}
