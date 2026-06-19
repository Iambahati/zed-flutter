# CLAUDE.md — Zed Flutter Extension

## What this project is

A Zed editor extension providing Dart and Flutter language support. Compiled to WebAssembly (`wasm32-wasip1`) and loaded by Zed at runtime.

## Tech stack

| Layer | Technology |
|---|---|
| Language | Rust 2021 edition |
| Extension API | `zed_extension_api = "0.7.0"` |
| Compile target | `wasm32-wasip1` |
| Grammar | `tree-sitter-dart` (UserNobody14), SHA-pinned in `extension.toml` |
| CI | GitHub Actions (`.github/workflows/ci.yml`) |

## Key files

| File | Purpose |
|---|---|
| `extension.toml` | Zed manifest: id, grammar, LSP registration |
| `src/lib.rs` | `FlutterExtension` struct, LSP command |
| `languages/dart/config.toml` | Language name, file extensions, indent settings |
| `languages/dart/highlights.scm` | Tree-sitter syntax captures |
| `languages/dart/brackets.scm` | Bracket pair matching |
| `languages/dart/indents.scm` | Auto-indent rules |
| `languages/dart/outline.scm` | Code outline / breadcrumbs |

## Build commands

`cargo` may not be on `PATH` in all environments — use the full path:

```bash
# Check Rust types (fast)
~/.cargo/bin/cargo check

# Build WASM (what Zed actually loads)
~/.cargo/bin/cargo build --target wasm32-wasip1 --release

# Lint
~/.cargo/bin/cargo clippy -- -D warnings

# Format
~/.cargo/bin/cargo fmt
```

## WASM sandbox constraints

- **No `std::env::var`** — the WASM sandbox blocks all environment variable reads. Use `zed_extension_api::current_platform()` for platform detection.
- **No filesystem access** — use `worktree` methods from the Zed API.
- **No network access** in Sprint 1 — Sprint 2 adds `zed::download_file` for SDK auto-download.

## Sprint 1 scope (this scaffold)

Everything in this repo is Sprint 1. It is intentionally minimal:
- Grammar queries have `; TODO Sprint 2: refine` markers where coverage is thin
- `language_server_command` returns an error if `dart` is not on PATH (no auto-download)

## Sprint boundaries

| Sprint | What to build | Key API |
|---|---|---|
| 2 | Auto-download Dart SDK | `zed::download_file`, `zed::make_file_executable` |
| 3 | Flutter commands | Zed slash commands / tasks API |
| 4 | Debugger | Zed DAP API (not yet stable) |

## Testing locally

1. `~/.cargo/bin/cargo build --target wasm32-wasip1 --release`
2. Open Zed → Extensions → Install Dev Extension → select this directory
3. Open any `.dart` file — verify syntax highlighting and that the Dart Language Server connects
4. Check `zed --foreground` terminal output for extension errors

## Publishing to Zed registry

Publishing requires a manual PR to `zed-industries/extensions`:
1. Add this repo as a git submodule
2. Update `extensions.toml`
3. Run `pnpm sort-extensions`

See: https://github.com/zed-industries/extensions
