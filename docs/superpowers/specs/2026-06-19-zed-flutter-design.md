---
title: Zed Flutter Extension — Scaffold Design
date: 2026-06-19
status: approved
---

# Zed Flutter Extension Scaffold Design

## Overview

A single unified Zed extension (ID: `flutter`) providing Dart language support and Flutter-aware LSP wiring for the Zed editor. Sprint 1 delivers the complete scaffold: tree-sitter grammar, Dart Analysis Server stub, CI, and all documentation. Full LSP download logic and Flutter-specific commands are deferred to later sprints.

## Architecture

Option A — Single flat extension (Dart + Flutter unified). One `extension.toml`, one Rust crate, one CI pipeline. No workspace split. Rationale: matches Zed's extension model, simplest contributor onboarding, and Flutter files are `.dart` files so no need for a separate Dart-only extension.

## Repository Layout

```
zed-flutter/
├── Cargo.toml                        # cdylib crate, zed_extension_api = "0.5"
├── Cargo.lock
├── extension.toml                    # id=flutter, schema_version=1
├── src/
│   └── lib.rs                        # FlutterExtension struct + LSP stub
├── languages/
│   └── dart/
│       ├── config.toml               # name=Dart, grammar=dart, path_suffixes=[dart]
│       ├── highlights.scm            # Tree-sitter syntax captures
│       ├── brackets.scm              # Bracket pair matching
│       ├── indents.scm               # Auto-indent rules
│       └── outline.scm               # Code outline / breadcrumbs
├── .github/
│   └── workflows/
│       └── ci.yml                    # build (wasm32-wasip1) + lint jobs
├── docs/
│   ├── MIGRATION.md                  # VS Code → Zed feature mapping
│   └── superpowers/specs/            # Design documents (this file)
├── CLAUDE.md                         # Project context for Claude Code
├── README.md
├── LICENSE                           # MIT, 2026, Iambahati
└── .gitignore
```

## Component Designs

### extension.toml

```toml
id = "flutter"
name = "Flutter"
description = "Dart and Flutter language support for Zed"
version = "0.1.0"
schema_version = 1
authors = ["Iambahati"]
repository = "https://github.com/Iambahati/zed-flutter"

[grammars.dart]
repository = "https://github.com/UserNobody14/tree-sitter-dart"
rev = "<pinned-commit-sha>"   # resolve during implementation: fetch latest SHA from UserNobody14/tree-sitter-dart main branch

[language_servers.dart-language-server]
name = "Dart Language Server"
languages = ["Dart"]
```

The grammar commit SHA must be pinned to a specific, reproducible revision. The `UserNobody14/tree-sitter-dart` repository is the most actively maintained tree-sitter grammar for Dart and is already used by other Zed extensions.

### Cargo.toml

```toml
[package]
name = "zed-flutter"
version = "0.1.0"
edition = "2021"

[lib]
crate-type = ["cdylib"]

[dependencies]
zed_extension_api = "0.5"
```

### src/lib.rs

`FlutterExtension` implements `zed::Extension`. The single required method is `language_server_command`, which:

1. Calls `worktree.which("dart")` to locate the Dart binary on `$PATH`
2. Returns `Ok(zed::Command { command: dart_path, args: vec!["language-server".into(), "--client-id=zed".into()], env: Default::default() })` on success
3. Returns `Err(...)` with a human-readable message if `dart` is not found

A `// TODO Sprint 2: auto-download Dart SDK if not found` comment marks the upgrade point explicitly.

The `register_extension!(FlutterExtension)` macro is called at module root.

### languages/dart/config.toml

```toml
name = "Dart"
grammar = "dart"
path_suffixes = ["dart"]
line_comments = ["// "]
tab_size = 2
hard_tabs = false
```

`tab_size = 2` follows the official Dart style guide (`dart format` default).

### Grammar query files

**highlights.scm** — captures derived from tree-sitter-dart node types:
- `@keyword` — `import`, `class`, `extends`, `implements`, `mixin`, `void`, `return`, `if`, `else`, `for`, `while`, `switch`, `case`, `break`, `continue`, `new`, `this`, `super`, `null`, `true`, `false`, `const`, `final`, `late`, `required`, `async`, `await`, `yield`
- `@type` — class names, type identifiers
- `@function` — method and function declarations and calls
- `@variable` — identifiers
- `@string` — string literals (single-quoted, double-quoted, multi-line, raw)
- `@number` — integer and double literals
- `@comment` — `// line` and `/* block */` comments
- `@operator` — `=>`, `??`, `?.`, `..`, `!`, `==`, `!=`, `<`, `>`
- `@punctuation.bracket` — `(`, `)`, `[`, `]`, `{`, `}`
- `@constant` — `const` declarations, enum values
- `@annotation` — `@override`, `@required`, `@deprecated` and other annotations

**brackets.scm** — `@open`/`@close` pairs for `()`, `[]`, `{}`

**indents.scm** — indent on `{`, dedent on `}`, continuation indent for multi-line argument lists

**outline.scm** — captures `class`, top-level `function_signature`, and `method_declaration` nodes for breadcrumb navigation

All `.scm` files include `; TODO Sprint 2: refine captures` comments where coverage is intentionally minimal.

### CI Workflow (.github/workflows/ci.yml)

Two jobs, both triggered on `push` and `pull_request` to `main`:

**build**
```
- rustup target add wasm32-wasip1
- cargo build --target wasm32-wasip1 --release
- assert target/wasm32-wasip1/release/zed_flutter.wasm exists
```

**lint**
```
- cargo fmt --check
- cargo clippy -- -D warnings
```

No publish job. Publishing to the Zed extension registry requires a manual PR to `zed-industries/extensions` adding this repo as a git submodule.

### MIGRATION.md

Side-by-side feature table mapping dart-vscode-ext / flutter-vscode-ext capabilities to their Zed equivalents:

| VS Code Feature | Zed Status | Notes |
|---|---|---|
| Dart syntax highlighting | Available (Sprint 1) | tree-sitter-dart grammar |
| Dart Analysis Server LSP | Available (Sprint 1 stub) | `dart language-server` via PATH |
| Auto-complete, go-to-def, hover | Follows from LSP | Zed handles via LSP protocol |
| Code formatting | Follows from LSP | `dart format` via LSP |
| Pub commands | Not yet | Sprint 3 |
| Flutter device picker | Not yet | Sprint 3 |
| Hot reload | Not yet | Sprint 3 |
| Debugger (DAP) | Not yet | Sprint 4, pending Zed DAP API |
| Test runner UI | Not yet | Future |
| Flutter DevTools integration | Not yet | Future |

### Sprint Plan

| Sprint | Scope | Deliverable |
|---|---|---|
| 1 (this) | Scaffold | Grammar + LSP stub + CI + all docs |
| 2 | LSP | Auto-download Dart SDK if not on PATH; `language_ids` mapping |
| 3 | Flutter commands | Hot reload task, device picker slash command |
| 4 | Debugger | DAP adapter once Zed debugger extension API stabilises |

## Decisions and Constraints

- Extension ID `flutter` is permanent and cannot contain "zed" or "extension" per Zed registry rules.
- License: MIT. Matches the dart-vscode-ext and flutter-vscode-ext source references used for migration analysis.
- `zed_extension_api = "0.5"` — must be kept in sync with the minimum Zed version users are expected to run. Update this as the API evolves.
- The `wasm32-wasip1` target is required for Zed extensions as of Zed 0.149+. Earlier targets (`wasm32-wasi`) are deprecated.
- No `std::env::var` usage in `lib.rs` — use `zed_extension_api::current_platform()` for platform detection per Zed's WASM sandbox restrictions.
- Grammar commit SHA must be pinned, not a branch ref, to guarantee reproducible builds.

## Out of Scope (Sprint 1)

- Dart SDK auto-download
- Flutter-specific slash commands
- DAP debugger adapter
- Pub/pubspec.yaml tooling
- Snippet definitions
- Icon theme
