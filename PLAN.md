# PLAN: ftsl

Frozen product decisions from a design grill. This file is the source of truth for behavior. Change it deliberately; update `README.md` and `AGENTS.md` when it changes.

## Goal

A small shell command, **`ftsl`**, that translates short text using **Grok Build headless mode** (`grok -p`) as the translation engine, authenticated via the user’s existing Grok Build / grok.com login (not the xAI developer API).

## Engine

| Decision | Choice |
|---|---|
| Engine | Grok Build CLI headless: `grok -p` / `--prompt-file` |
| Auth | Existing `grok login` session (`~/.grok/auth.json`). No `XAI_API_KEY` path in v1 |
| Model | Pin a cheap default: `grok-composer-2.5-fast` via `grok -m`. Override with env `FTSL_MODEL` if set. No CLI `-m` flag |
| Turns | `--max-turns 1` |
| Tools | Strip agent tools aggressively (`--disallowed-tools` including shell, edit, web, Agent, etc.) |
| Output format | `--output-format plain` |
| Reasoning | Prefer lowest effort available (`--reasoning-effort none` or `minimal` / `low` if `none` unsupported) |
| Detect + translate | **One** headless call (prompt-only). No local language detector |

**Rationale:** Consumer Grok / SuperGrok chat subscriptions are separate from the xAI API. Headless uses the same login as Grok Build TUI, which matches “use my Grok subscription.”

## Language routes

| Detected language | Translate to |
|---|---|
| Japanese | English |
| English | Japanese |
| Korean | Japanese |
| Any other / unusable | **Error** (no silent fallback) |

Ambiguous pure-Latin (including possible romaji): model judgment; treat as English when clearly English-like; if truly ambiguous → `ERROR:`. No special romaji rules in v1.

## Yomigana (when Japanese has kanji)

When the relevant Japanese string contains **at least one kanji**, append a **full hiragana reading** in halfwidth parentheses on the same line. Model judges kanji presence (no local detector).

| Route | Kanji condition | Success stdout |
|---|---|---|
| JA → EN | **source** has kanji | `<English> (<full hiragana reading of source>)` |
| JA → EN | source is kana only | `<English>` only |
| EN → JA | **translation** has kanji | `<Japanese> (<full hiragana reading of that Japanese>)` |
| EN → JA | translation is kana only | `<Japanese>` only |
| KO → JA | same as EN → JA | same as EN → JA |

Format rules:

1. Single line; one space before `(`; halfwidth `(` `)`.
2. Reading = entire Japanese phrase as continuous hiragana (not inline `漢字(かんじ)`).
3. Prefer all-hiragana: kanji→hiragana; hiragana unchanged; katakana→hiragana.
4. Parenthetical is **only** the reading (no romaji, glosses, or labels).
5. No quotes, labels, markdown, or extra lines.
6. If Japanese has no kanji, do **not** append `()`.

Examples:

```text
彼は医者です  →  He is a doctor (かれはいしゃです)
こんにちは    →  Hello
he is a doctor →  彼は医者です (かれはいしゃです)   # when translation uses kanji
hello         →  こんにちは                         # kana only → no brackets
```

## CLI surface

| Decision | Choice |
|---|---|
| Command name | `ftsl` |
| Input | **Args only**. Join all non-flag args with single spaces |
| Flags (v1) | `-h` / `--help` only |
| Env (v1) | `FTSL_MODEL` — optional override of the pinned cheap model |
| Success stdout | **Translation only** (plus a trailing newline). May include trailing ` (yomigana)` when Japanese has kanji. No other metadata |
| Failure | Message on **stderr**, exit code **≠ 0** |
| Stdin / files | Out of scope for v1 |

Examples:

```bash
ftsl "こんにちは"
ftsl hello world          # text = "hello world"
ftsl "안녕하세요"
```

## Error protocol

The model must respond with **either**:

1. The translation only (optionally with yomigana parentheses per rules above), or  
2. A single line whose first characters are `ERROR:` (e.g. `ERROR: unsupported language`).

Wrapper rules:

| Condition | Behavior |
|---|---|
| No text args | stderr usage, exit 2 |
| `grok` not on `PATH` | stderr, exit 127 |
| `grok` exits non-zero | surface stderr from grok if useful; exit non-zero |
| stdout starts with `ERROR:` | print that line to stderr, exit 1 |
| Empty stdout after success exit | stderr, exit 1 |

## Repo layout

```
ftsl/
  PLAN.md       # this file
  README.md     # humans: install, usage, smoke checks
  AGENTS.md     # Grok Build / agents: how to work here
  Makefile      # make install / uninstall
  bin/ftsl      # executable Bash script
```

## Install

- `make install` with `PREFIX ?= $(HOME)` → symlink `bin/ftsl` to `$(PREFIX)/bin/ftsl`.
- User must have `$(PREFIX)/bin` on `PATH` and a working `grok login`.

## Verification (v1)

**Manual smoke only** (documented in README). No automated test suite, no mock `grok`.

Checklist:

1. `ftsl --help` exits 0  
2. `ftsl` with no args → usage on stderr, non-zero  
3. Japanese kana-only → English (no parentheses)  
4. Japanese with kanji → English + `(full reading)`  
5. English → Japanese (with `(reading)` only if translation has kanji)  
6. Korean → Japanese (same yomigana rule as EN→JA)  
7. Unsupported language (e.g. French) → `ERROR:` path, non-zero  
8. `command -v grok` fails case (temporary PATH) → clear error  

## Non-goals (v1)

- xAI API / `XAI_API_KEY` client  
- stdin or `-f` file input  
- JSON / metadata stdout  
- Automated tests  
- Subcommands, browser automation, package-manager distribution  
- Multi-engine backends  

## Future (only if requested)

- `--json` / verbose detect metadata  
- stdin support  
- Optional API engine behind the same CLI  
- Mockable `FTSL_GROK_CMD` for tests  
- CLI `-m` / `--model` flag (env `FTSL_MODEL` already covers override)  

