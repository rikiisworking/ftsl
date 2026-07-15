# AGENTS.md — ftsl

Instructions for coding agents (including Grok Build) working in this repository.

## What this repo is

**ftsl** is a tiny Bash CLI that translates text by shelling out to **Grok Build headless** (`grok -p`). It is not an xAI REST API client.

Authoritative behavior: **`PLAN.md`**. Human usage: **`README.md`**.

## Before changing behavior

1. Read `PLAN.md`.  
2. If the change alters UX, routes, engine, or error handling, **update `PLAN.md` first**, then `README.md`, then code.  
3. Do not invent features from non-goals in `PLAN.md` unless the user explicitly asks.

## Implementation constraints

- **Language:** Bash (`bin/ftsl`). Prefer portable Bash; shebang `#!/usr/bin/env bash`.  
- **Engine:** Call the `grok` CLI only. Do **not** add `XAI_API_KEY` / `api.x.ai` clients in v1.  
- **Stdout purity:** On success, print **only** the translation (plus newline; may include yomigana parentheses). No progress, no “Translating…”, no logs on stdout.  
- **Diagnostics:** stderr only.  
- **One headless call** per invocation for detect+route+translate.  
- **Strict headless:** `--max-turns 1`, strip tools (shell/edit/web/Agent/etc.), `--output-format plain`.  
- **Model:** pin cheap default `grok-composer-2.5-fast` via `-m`; honor `FTSL_MODEL` when set. No CLI model flag.  
- **User text safety:** Pass source text via `--prompt-file` (or equivalent) so shell metacharacters in input cannot break the invocation.  
- **ERROR protocol:** If model output starts with `ERROR:`, treat as failure (stderr + exit 1).

## Files you may edit

| Path | Role |
|---|---|
| `bin/ftsl` | Main program |
| `Makefile` | `install` / `uninstall` |
| `PLAN.md` | Spec (when behavior changes) |
| `README.md` | Docs + manual smoke checklist |
| `AGENTS.md` | This file |

Do not add large frameworks, Node/Go rewrites, or CI unless asked.

## Suggested implement / fix loop

1. Align with `PLAN.md`.  
2. Edit `bin/ftsl` (and Makefile if install paths change).  
3. Run the **manual smoke checklist** in `README.md` when `grok` auth is available.  
4. Keep the script short and readable; comments only where the prompt contract or exit codes are non-obvious.

## Prompt contract (must stay aligned with PLAN)

The fixed rules sent to `grok` must encode:

1. Detect language of the user text.  
2. Routes: JA→EN, EN→JA, KO→JA.  
3. Otherwise respond with a single line starting with `ERROR:` (e.g. `ERROR: unsupported language`).  
4. On success, output **only** the translation — no quotes, no labels, no explanation.  
5. **Yomigana:** if JA→EN and source has kanji → `English (full hiragana reading of source)`; if EN/KO→JA and translation has kanji → `Japanese (full hiragana reading)`. Continuous hiragana, halfwidth parens, space before `(`. No parentheses when Japanese is kana-only.

## Out of scope unless the user asks

API engine, stdin/`-f`, JSON output, automated tests, CLI model flag, package managers beyond Make.
