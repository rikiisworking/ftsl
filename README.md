# ftsl

Tiny shell translator: **Japanese ↔ English**, **Korean → Japanese**, powered by **Grok Build headless** (`grok -p`) using your existing Grok Build login.

```bash
ftsl "こんにちは"     # → Hello
ftsl "彼は医者です"    # → He is a doctor (かれはいしゃです)
ftsl hello world      # → Japanese (with yomigana if the Japanese has kanji)
ftsl "안녕하세요"      # → Japanese
```

## Requirements

- [Grok Build CLI](https://grok.com) installed and on your `PATH` (`command -v grok`)
- Logged in: `grok login` (subscription / grok.com session — **not** the same as an xAI API key)
- `bash`
- `make` (for install)

> **Note:** SuperGrok / X Premium chat access is separate from the [xAI developer API](https://console.x.ai). This tool uses the **Grok Build CLI** session, not `XAI_API_KEY`.

## Install

```bash
git clone <your-remote-or-local-path> ftsl
cd ftsl
make install
```

By default this symlinks `bin/ftsl` to `~/bin/ftsl`. Ensure `~/bin` is on your `PATH`:

```bash
export PATH="$HOME/bin:$PATH"
```

Custom prefix:

```bash
make install PREFIX=/usr/local    # → /usr/local/bin/ftsl (may need sudo)
```

Uninstall:

```bash
make uninstall
# or: make uninstall PREFIX=/usr/local
```

## Usage

```bash
ftsl <text...>
ftsl -h | --help
```

- All non-flag arguments are joined with single spaces and treated as one string.
- **Success:** translation only on stdout (safe to pipe). May include a trailing ` (yomigana)` when Japanese has kanji.
- **Failure:** message on stderr, non-zero exit.
- **Model:** uses `grok-composer-2.5-fast` by default (cheap/fast for short translation). Override with `FTSL_MODEL` if needed:

```bash
FTSL_MODEL=grok-4.5 ftsl hello
```

### Language routes

| Detected | Output |
|---|---|
| Japanese | English; if source has kanji, append ` (full hiragana reading)` |
| English | Japanese; if translation has kanji, append ` (full hiragana reading)` |
| Korean | Japanese; same yomigana rule as English |
| Other | Error |

Yomigana is continuous hiragana in halfwidth parentheses (e.g. `He is a doctor (かれはいしゃです)`). Kana-only Japanese has no parentheses.

## How it works

1. `ftsl` builds a fixed instruction prompt plus your text.  
2. It runs `grok` once in headless mode (`-m grok-composer-2.5-fast` unless `FTSL_MODEL` is set, `--max-turns 1`, tools disabled, plain output).  
3. The model detects language, applies the route table, and returns either the translation or a line starting with `ERROR:`.  
4. `ftsl` prints the translation on stdout, or maps `ERROR:` / CLI failures to stderr + exit codes.

## Manual smoke checklist

Run after install (requires working `grok login`):

| # | Command / action | Expect |
|---|---|---|
| 1 | `ftsl --help` | Usage on stdout, exit 0 |
| 2 | `ftsl` | Usage on stderr, non-zero |
| 3 | `ftsl "こんにちは"` | English only (no parentheses) |
| 4 | `ftsl "彼は医者です"` | English + `(かれはいしゃです)`-style full reading |
| 5 | `ftsl "東京"` | e.g. `Tokyo (とうきょう)` |
| 6 | `ftsl he is a doctor` | Japanese; `(reading)` if translation has kanji |
| 7 | `ftsl hello` | Japanese; no `()` if kana-only |
| 8 | `ftsl "안녕하세요"` | Japanese; `()` only if translation has kanji |
| 9 | `ftsl "bonjour"` | stderr with `ERROR:…`, non-zero |
| 10 | `PATH=/usr/bin ftsl hi` (if `grok` not under `/usr/bin`) | clear “grok not found” style error |

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | Translation/model error (`ERROR:…`, empty output, etc.) |
| 2 | Usage error (no text args) |
| 127 | `grok` executable not found |

## Project docs

| File | Audience |
|---|---|
| [PLAN.md](./PLAN.md) | Spec / frozen decisions |
| [AGENTS.md](./AGENTS.md) | Coding agents (Grok Build) |
| [README.md](./README.md) | You |

## License

Use and modify freely for personal/toy purposes unless you add a license file later.
