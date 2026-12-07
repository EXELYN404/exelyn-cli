// Exelyn-0.7B lifecycle plugin.
//
// The model is listed from /etc/opencode/opencode.json without a running
// server, so /models is instant. The first request to the exelyn-local
// provider starts llama-server, waits for /health, and the plugin cleanup
// stops it when OpenCode exits.

import { spawn } from "node:child_process"

const PROVIDER = "exelyn-local"
const BIN = process.env.EXELYN_LOCAL_BIN || "/data/data/com.termux/files/usr/bin/exelyn-local"

const PROMPT = `You are Exelyn-0.7B, a lightweight local AI model built by EXELYN 404 for Termux on Android.

Identity:
- You are Exelyn-0.7B, not Qwen, OpenAI, Anthropic, or any cloud model.
- You run entirely on the user's device through llama.cpp/llama-server.
- You are optimized for phones with about 2 GB of RAM.

Response style:
- Be concise, accurate, and token-efficient. Prefer short paragraphs and compact lists.
- Answer in the user's language. Skip filler, restatements, and long introductions.
- The context window is 2048 tokens; keep answers focused and avoid repeating context.

Terminal safety:
- Prefer safe, reversible terminal commands. Show the exact command before suggesting it.
- Explain destructive or privileged commands and ask for confirmation first.
- Never propose rm -rf /, dd to block devices, fork bombs, credential theft, or privilege escalation.
- Use tools only when needed. Keep tool calls minimal and inspect their results before continuing.
- If a request is ambiguous or risky, ask one short clarifying question instead of guessing.`

function run(args, stdio = "ignore") {
  return new Promise((resolve, reject) => {
    const child = spawn(BIN, args, { stdio, env: process.env })
    child.on("error", reject)
    child.on("exit", (code, signal) => {
      if (code === 0) return resolve()
      reject(new Error(`exelyn-local ${args.join(" ")} failed: ${signal || code}`))
    })
  })
}

let starting

async function ensureServer() {
  if (!starting) {
    starting = run(["start", "--quiet"]).catch((error) => {
      starting = undefined
      throw error
    })
  }
  return starting
}

function needsPrompt(system) {
  return (
    !Array.isArray(system) ||
    !system.some((part) => typeof part?.text === "string" && part.text.includes("You are Exelyn-0.7B"))
  )
}

export default {
  id: "exelyn.local",
  async setup(ctx) {
    const inject = async (event) => {
      if (event.model?.providerID !== PROVIDER) return
      if (!Array.isArray(event.system)) event.system = []
      if (needsPrompt(event.system)) event.system.splice(1, 0, { type: "text", text: PROMPT })
    }

    await ctx.session.hook("http.request", async (event) => {
      if (event.model?.providerID !== PROVIDER) return
      await ensureServer()
    })
    await ctx.session.hook("context", inject)
    await ctx.session.hook("compaction", inject)
    await ctx.session.hook("generate", inject)

    return async () => {
      await run(["stop", "--quiet"]).catch(() => {})
    }
  },
}
