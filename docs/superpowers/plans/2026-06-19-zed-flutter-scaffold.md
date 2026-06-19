# Zed Flutter Extension Scaffold — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Scaffold a complete, buildable Zed extension repository for Dart and Flutter with tree-sitter grammar, Dart Analysis Server LSP stub, GitHub Actions CI, and full developer documentation.

**Architecture:** Single flat Rust crate compiled to `wasm32-wasip1`, registered as a Zed extension. Grammar is sourced from the external `tree-sitter-dart` repo (pinned SHA). LSP stub locates `dart` on `$PATH` and delegates to `dart language-server`; auto-download is Sprint 2.

**Tech Stack:** Rust 2021 edition, `zed_extension_api = "0.7.0"`, `wasm32-wasip1` target, tree-sitter-dart grammar, GitHub Actions.

## Global Constraints

- Extension ID: `flutter` — permanent, cannot change post-publication
- License: MIT
- `zed_extension_api = "0.7.0"` — do not downgrade
- Compile target: `wasm32-wasip1` (required for Zed 0.149+; `wasm32-wasi` is deprecated)
- No `std::env::var` calls in `lib.rs` — WASM sandbox blocks them
- Grammar SHA pinned to `a9bdfa3db2fbc9b9f12c93450d04a671f33a5102` (tree-sitter-dart `main` as of 2026-06-19)
- No `Co-Authored-By: Claude` in any commit message
- `tab_size = 2` for Dart (official Dart style guide)

---

## File Map

| File | Action | Responsibility |
|---|---|---|
| `.gitignore` | Create | Ignore build artifacts, IDE files |
| `LICENSE` | Create | MIT license text |
| `Cargo.toml` | Create | Crate definition, `cdylib` target, dependencies |
| `extension.toml` | Create | Zed manifest: id, grammar, language server registration |
| `src/lib.rs` | Create | `FlutterExtension` struct, `language_server_command` LSP stub |
| `languages/dart/config.toml` | Create | Language name, grammar ref, file extensions, indentation |
| `languages/dart/highlights.scm` | Create | Tree-sitter syntax captures for Dart |
| `languages/dart/brackets.scm` | Create | Bracket pair matching |
| `languages/dart/indents.scm` | Create | Auto-indent rules |
| `languages/dart/outline.scm` | Create | Code outline / breadcrumb captures |
| `.github/workflows/ci.yml` | Create | Build (WASM) + lint CI jobs |
| `README.md` | Create | Features, install, prerequisites, contributing |
| `CLAUDE.md` | Create | Project context for Claude Code sessions |
| `docs/MIGRATION.md` | Create | VS Code → Zed feature mapping table |
| `.gitkeep` | Delete | Remove placeholder file |

---

## Prerequisites (run once before starting tasks)

```bash
# Install Rust if not present
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Add WASM target
rustup target add wasm32-wasip1

# Verify
rustup target list --installed | grep wasm32-wasip1
# Expected: wasm32-wasip1
```

---

## Task 1: Project foundation — .gitignore, LICENSE, Cargo.toml

**Files:**
- Create: `.gitignore`
- Create: `LICENSE`
- Create: `Cargo.toml`
- Delete: `.gitkeep`

**Interfaces:**
- Produces: buildable Rust crate that compiles (no lib.rs yet — Cargo.toml only)

---

- [ ] **Step 1: Remove the placeholder file**

```bash
rm .gitkeep
```

- [ ] **Step 2: Create `.gitignore`**

```
/target/
Cargo.lock
*.wasm
.DS_Store
.zed/
```

> Note: `Cargo.lock` is excluded because this is a library crate (WASM). Binary crates commit the lock file; library crates don't.

- [ ] **Step 3: Create `LICENSE`**

```
MIT License

Copyright (c) 2026 Iambahati

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 4: Create `Cargo.toml`**

```toml
[package]
name = "zed-flutter"
version = "0.1.0"
edition = "2021"

[lib]
crate-type = ["cdylib"]

[dependencies]
zed_extension_api = "0.7.0"
```

- [ ] **Step 5: Create a stub `src/lib.rs` so Cargo can compile**

```bash
mkdir -p src
```

```rust
// src/lib.rs — temporary stub; replaced in Task 3
```

- [ ] **Step 6: Verify Cargo parses the manifest**

```bash
cargo metadata --no-deps --format-version 1 | python3 -c "import json,sys; d=json.load(sys.stdin); print(d['packages'][0]['name'])"
```

Expected output: `zed-flutter`

- [ ] **Step 7: Commit**

```bash
git add .gitignore LICENSE Cargo.toml src/lib.rs
git rm .gitkeep
git commit -m "chore: project foundation — gitignore, license, Cargo.toml"
```

---

## Task 2: Zed manifest — extension.toml

**Files:**
- Create: `extension.toml`

**Interfaces:**
- Produces: `extension.toml` registering grammar `dart` (SHA-pinned) and language server `dart-language-server`
- Consumed by: Zed at extension load time; also by Task 4 (language config must match `languages = ["Dart"]`)

---

- [ ] **Step 1: Create `extension.toml`**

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
rev = "a9bdfa3db2fbc9b9f12c93450d04a671f33a5102"

[language_servers.dart-language-server]
name = "Dart Language Server"
languages = ["Dart"]
```

- [ ] **Step 2: Verify the file is valid TOML**

```bash
python3 -c "
import tomllib
with open('extension.toml', 'rb') as f:
    d = tomllib.load(f)
print('id:', d['id'])
print('grammar rev:', d['grammars']['dart']['rev'])
print('lsp languages:', d['language_servers']['dart-language-server']['languages'])
"
```

Expected output:
```
id: flutter
grammar rev: a9bdfa3db2fbc9b9f12c93450d04a671f33a5102
lsp languages: ['Dart']
```

- [ ] **Step 3: Commit**

```bash
git add extension.toml
git commit -m "feat: add extension.toml with dart grammar and LSP registration"
```

---

## Task 3: Rust LSP stub — src/lib.rs

**Files:**
- Modify: `src/lib.rs` (replace stub from Task 1)

**Interfaces:**
- Consumes: `zed_extension_api` crate (from Task 1's `Cargo.toml`)
- Produces: `FlutterExtension` struct implementing `zed::Extension`; `language_server_command` returns `dart language-server` path or an error string

---

- [ ] **Step 1: Write `src/lib.rs`**

```rust
use zed_extension_api::{self as zed, LanguageServerId, Result};

struct FlutterExtension;

impl zed::Extension for FlutterExtension {
    fn new() -> Self {
        FlutterExtension
    }

    fn language_server_command(
        &mut self,
        _language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<zed::Command> {
        // TODO Sprint 2: auto-download Dart SDK if not found on PATH
        let dart_path = worktree.which("dart").ok_or_else(|| {
            "dart not found on PATH — install the Dart SDK: https://dart.dev/get-dart".to_string()
        })?;

        Ok(zed::Command {
            command: dart_path,
            args: vec!["language-server".into(), "--client-id=zed".into()],
            env: Default::default(),
        })
    }
}

zed::register_extension!(FlutterExtension);
```

- [ ] **Step 2: Verify it compiles for the host (fast check)**

```bash
cargo check
```

Expected: no errors. Warnings about unused imports are fine; errors are not.

- [ ] **Step 3: Build for the WASM target**

```bash
cargo build --target wasm32-wasip1 --release
```

Expected: finishes without errors. First run downloads crates and may take 1–3 minutes.

- [ ] **Step 4: Verify the WASM artifact exists**

```bash
ls -lh target/wasm32-wasip1/release/zed_flutter.wasm
```

Expected: file present, size > 0 bytes (typically 100KB–2MB before Zed strips it).

- [ ] **Step 5: Run clippy**

```bash
cargo clippy -- -D warnings
```

Expected: no warnings promoted to errors.

- [ ] **Step 6: Format**

```bash
cargo fmt
```

- [ ] **Step 7: Commit**

```bash
git add src/lib.rs
git commit -m "feat: add FlutterExtension LSP stub wiring dart language-server"
```

---

## Task 4: Language configuration — languages/dart/

**Files:**
- Create: `languages/dart/config.toml`

**Interfaces:**
- Consumes: grammar name `"dart"` (must match `[grammars.dart]` key in `extension.toml` from Task 2)
- Produces: language named `"Dart"` (must match `languages = ["Dart"]` in `extension.toml`)

---

- [ ] **Step 1: Create directory**

```bash
mkdir -p languages/dart
```

- [ ] **Step 2: Create `languages/dart/config.toml`**

```toml
name = "Dart"
grammar = "dart"
path_suffixes = ["dart"]
line_comments = ["// "]
tab_size = 2
hard_tabs = false
```

- [ ] **Step 3: Verify TOML parses and name/grammar match extension.toml**

```bash
python3 -c "
import tomllib
with open('languages/dart/config.toml', 'rb') as f:
    lang = tomllib.load(f)
with open('extension.toml', 'rb') as f:
    ext = tomllib.load(f)
assert lang['name'] in ext['language_servers']['dart-language-server']['languages'], \
    f'Language name mismatch: {lang[\"name\"]} not in LSP languages list'
assert lang['grammar'] in ext['grammars'], \
    f'Grammar mismatch: {lang[\"grammar\"]} not in grammars'
print('OK — name and grammar keys are consistent')
"
```

Expected: `OK — name and grammar keys are consistent`

- [ ] **Step 4: Commit**

```bash
git add languages/dart/config.toml
git commit -m "feat: add Dart language config (tab_size=2, path_suffixes=[dart])"
```

---

## Task 5: Tree-sitter grammar queries

**Files:**
- Create: `languages/dart/highlights.scm`
- Create: `languages/dart/brackets.scm`
- Create: `languages/dart/indents.scm`
- Create: `languages/dart/outline.scm`

**Interfaces:**
- Consumes: tree-sitter-dart node names (grammar SHA `a9bdfa3db2fbc9b9f12c93450d04a671f33a5102`)
- Produces: syntax highlighting, bracket matching, indentation, and outline navigation

> These query files are validated at runtime by Zed, not by `cargo build`. The test for this task is loading the extension in Zed dev mode and opening a `.dart` file.

---

- [ ] **Step 1: Create `languages/dart/highlights.scm`**

```scheme
; Keywords — control flow
[
  "if" "else" "switch" "case" "default" "when"
] @keyword.conditional

[
  "for" "while" "do" "in"
] @keyword.repeat

[
  "return" "yield" "break" "continue"
] @keyword.return

[
  "try" "catch" "finally" "throw" "rethrow" "on"
] @keyword.exception

; Keywords — declarations
[
  "class" "abstract" "extends" "implements" "mixin" "with"
  "enum" "extension"
] @keyword.type

[
  "import" "export" "library" "part" "show" "hide" "as" "deferred"
] @keyword.import

[
  "const" "final" "var" "late" "required"
  "static" "covariant" "external" "factory"
  "get" "set" "operator"
  "async" "await" "sync" "new" "this" "super"
] @keyword

"void" @type.builtin

; Built-in constants
["null" "true" "false"] @constant.builtin

; Types
(type_identifier) @type

; Functions and methods
(function_signature name: (identifier) @function)
(method_signature name: (identifier) @function.method)
(constructor_signature name: (identifier) @constructor)

; Function/method calls
(invocation_expression
  function: (identifier) @function.call)
(invocation_expression
  function: (selector
    (identifier) @function.method.call))

; Annotations (@override, @required, @deprecated, etc.)
(annotation "@" @attribute (identifier) @attribute)

; String literals
(string_literal) @string

; Number literals
(decimal_integer_literal) @number
(hex_integer_literal) @number
(decimal_floating_point_literal) @number.float

; Comments
(comment) @comment
(documentation_comment) @comment.documentation

; Operators
[
  "=>" "??" "?." ".." "?" "!" "~"
  "==" "!=" "<" ">" "<=" ">="
  "&&" "||"
  "+" "-" "*" "/" "%" "~/"
  "&" "|" "^" "<<" ">>" ">>>"
  "=" "+=" "-=" "*=" "/=" "~/=" "%=" "??="
  "..." "...?"
] @operator

; Punctuation
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["." "," ";" ":"] @punctuation.delimiter

; TODO Sprint 2: add @variable, @variable.parameter, @constant for const declarations
```

- [ ] **Step 2: Create `languages/dart/brackets.scm`**

```scheme
("(" @open ")" @close)
("[" @open "]" @close)
("{" @open "}" @close)

; TODO Sprint 2: add string interpolation brackets ${ }
```

- [ ] **Step 3: Create `languages/dart/indents.scm`**

```scheme
[
  (block)
  (class_body)
  (arguments)
  (formal_parameter_list)
  (switch_block)
] @indent

; TODO Sprint 2: refine — add list_literal, map_literal, cascade expressions
```

- [ ] **Step 4: Create `languages/dart/outline.scm`**

```scheme
(class_declaration
  name: (identifier) @name) @item

(mixin_declaration
  name: (identifier) @name) @item

(extension_declaration
  name: (identifier) @name) @item

(function_declaration
  name: (identifier) @name) @item

(method_declaration
  name: (identifier) @name) @item

; TODO Sprint 2: add enum_declaration, constructor_declaration
```

- [ ] **Step 5: Verify all four files exist and are non-empty**

```bash
for f in highlights.scm brackets.scm indents.scm outline.scm; do
  wc -l "languages/dart/$f"
done
```

Expected: all four lines show > 0 line count.

- [ ] **Step 6: Load extension in Zed dev mode (manual test)**

In Zed: open the Extensions panel → click "Install Dev Extension" → select the `zed-flutter` repo root directory.

Open any `.dart` file. Verify:
- File is detected as "Dart" in the language selector (bottom status bar)
- Keywords like `class`, `void`, `return` are highlighted in a distinct color
- Strings are colored differently from identifiers
- Comments are dimmed/colored

If Zed reports grammar errors in the developer console (`zed --foreground`), fix the offending `.scm` query before committing.

- [ ] **Step 7: Commit**

```bash
git add languages/dart/
git commit -m "feat: add Dart tree-sitter grammar queries (highlights, brackets, indents, outline)"
```

---

## Task 6: GitHub Actions CI

**Files:**
- Create: `.github/workflows/ci.yml`

**Interfaces:**
- Consumes: `Cargo.toml`, `src/lib.rs` (must be present for build job to succeed)
- Produces: two CI jobs (`build`, `lint`) that run on every push and PR to `main`

---

- [ ] **Step 1: Create directory**

```bash
mkdir -p .github/workflows
```

- [ ] **Step 2: Create `.github/workflows/ci.yml`**

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

env:
  CARGO_TERM_COLOR: always

jobs:
  build:
    name: Build WASM
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust stable
        uses: dtolnay/rust-toolchain@stable
        with:
          targets: wasm32-wasip1

      - name: Cache Cargo registry
        uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry
            ~/.cargo/git
            target/
          key: ${{ runner.os }}-cargo-${{ hashFiles('**/Cargo.toml') }}
          restore-keys: ${{ runner.os }}-cargo-

      - name: Build extension (WASM)
        run: cargo build --target wasm32-wasip1 --release

      - name: Verify WASM artifact
        run: test -f target/wasm32-wasip1/release/zed_flutter.wasm

  lint:
    name: Lint
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust stable
        uses: dtolnay/rust-toolchain@stable
        with:
          components: rustfmt, clippy
          targets: wasm32-wasip1

      - name: Cache Cargo registry
        uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry
            ~/.cargo/git
            target/
          key: ${{ runner.os }}-cargo-lint-${{ hashFiles('**/Cargo.toml') }}
          restore-keys: ${{ runner.os }}-cargo-lint-

      - name: Check formatting
        run: cargo fmt --check

      - name: Clippy
        run: cargo clippy -- -D warnings
```

- [ ] **Step 3: Verify YAML is valid**

```bash
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/ci.yml'))" && echo "YAML OK"
```

Expected: `YAML OK`

- [ ] **Step 4: Commit and push to trigger CI**

```bash
git add .github/workflows/ci.yml
git commit -m "ci: add GitHub Actions build and lint workflow"
git push --force-with-lease origin main
```

After pushing, open `https://github.com/Iambahati/zed-flutter/actions` and verify both `Build WASM` and `Lint` jobs pass (green). If they fail, fix the reported error before proceeding.

---

## Task 7: Documentation — README, CLAUDE.md, MIGRATION.md

**Files:**
- Create: `README.md`
- Create: `CLAUDE.md`
- Create: `docs/MIGRATION.md`

**Interfaces:**
- No code interfaces — pure documentation

---

- [ ] **Step 1: Create `README.md`**

```markdown
# Flutter — Zed Extension

Dart and Flutter language support for the [Zed](https://zed.dev) editor.

## Features

- **Syntax highlighting** — via tree-sitter-dart grammar
- **LSP** — Dart Analysis Server (`dart language-server`) for auto-complete, go-to-definition, hover, diagnostics, and code formatting
- **Bracket matching** — `()`, `[]`, `{}`
- **Auto-indent** — block-aware indentation
- **Code outline** — classes, functions, and methods in the breadcrumb bar

## Prerequisites

Install the [Dart SDK](https://dart.dev/get-dart) and ensure `dart` is on your `$PATH`:

```bash
dart --version
# Dart SDK version: 3.x.x
```

Flutter developers: the Dart SDK ships with Flutter, so `flutter/bin` on your PATH is sufficient.

## Installation

### From the Zed Extension Registry (once published)

Open Zed → `Extensions` → search `Flutter` → Install.

### Development (local)

1. Clone this repository
2. Open Zed → `Extensions` → `Install Dev Extension`
3. Select the cloned directory

## Contributing

1. Fork and clone
2. Install prerequisites: `rustup target add wasm32-wasip1`
3. Build: `cargo build --target wasm32-wasip1 --release`
4. Load in Zed via "Install Dev Extension"
5. Open a `.dart` file and verify your changes
6. Submit a PR against `main`

See [docs/MIGRATION.md](docs/MIGRATION.md) for the VS Code → Zed feature roadmap.

## Sprint Roadmap

| Sprint | Scope |
|---|---|
| 1 (current) | Grammar + LSP stub + CI |
| 2 | Auto-download Dart SDK; `language_ids` mapping |
| 3 | Hot reload task; device picker slash command |
| 4 | DAP debugger adapter |

## License

MIT — see [LICENSE](LICENSE).
```

- [ ] **Step 2: Create `CLAUDE.md`**

```markdown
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

```bash
# Check Rust types (fast)
cargo check

# Build WASM (what Zed actually loads)
cargo build --target wasm32-wasip1 --release

# Lint
cargo clippy -- -D warnings

# Format
cargo fmt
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

1. `cargo build --target wasm32-wasip1 --release`
2. Open Zed → Extensions → Install Dev Extension → select this directory
3. Open any `.dart` file — verify syntax highlighting and that the Dart Language Server connects
4. Check `zed --foreground` terminal output for extension errors

## Publishing to Zed registry

Publishing requires a manual PR to `zed-industries/extensions`:
1. Add this repo as a git submodule
2. Update `extensions.toml`
3. Run `pnpm sort-extensions`

See: https://github.com/zed-industries/extensions
```

- [ ] **Step 3: Create `docs/MIGRATION.md`**

```markdown
# VS Code → Zed Migration Guide

This document maps features from the [Dart VS Code extension](https://github.com/Dart-Code/Dart-Code) and [Flutter VS Code extension](https://github.com/Dart-Code/Dart-Code) to their Zed equivalents.

## Feature Status

| VS Code Feature | Zed Status | Sprint | Notes |
|---|---|---|---|
| Dart syntax highlighting | ✅ Available | 1 | tree-sitter-dart grammar |
| Dart Analysis Server (LSP) | ✅ Available (stub) | 1 | `dart language-server` via PATH |
| Auto-complete | ✅ Via LSP | 1 | Zed handles LSP completions natively |
| Go-to-definition | ✅ Via LSP | 1 | |
| Hover documentation | ✅ Via LSP | 1 | |
| Inline diagnostics | ✅ Via LSP | 1 | |
| `dart format` on save | ✅ Via LSP | 1 | Enable in Zed settings |
| Dart SDK auto-install | 🔄 Planned | 2 | Currently requires `dart` on PATH |
| `language_ids` LSP mapping | 🔄 Planned | 2 | Aligns Zed language names with LSP |
| Hot reload | 🔄 Planned | 3 | Flutter-specific Zed task |
| Flutter device picker | 🔄 Planned | 3 | Zed slash command |
| `flutter run` task | 🔄 Planned | 3 | |
| `pub get` / `pub upgrade` | 🔄 Planned | 3 | |
| Debugger (DAP) | 🔜 Future | 4 | Blocked on Zed DAP extension API |
| Flutter DevTools integration | 🔜 Future | 4+ | |
| Test runner UI | 🔜 Future | 4+ | |
| Widget inspector | 🔜 Future | TBD | Requires Zed custom panel API |

## Key differences from VS Code

### No separate Dart + Flutter extensions

In VS Code, Dart and Flutter are two separate extensions. In Zed, this is a single unified extension (`flutter`) because Flutter apps are Dart files — the file extension is the same.

### LSP is shared, not bundled

VS Code extensions bundle their own copy of the Dart Analysis Server. The Zed extension delegates to the `dart` binary already on your PATH (Sprint 1) or downloads the SDK itself (Sprint 2). This means:

- **Sprint 1**: you must have the Dart SDK (or Flutter SDK) installed and on PATH before installing this extension.
- **Sprint 2**: the extension will auto-download and manage the SDK for you.

### Grammar engine is different

VS Code uses a TextMate grammar (`.json` / `.tmLanguage`). Zed uses a [tree-sitter](https://tree-sitter.github.io/tree-sitter/) grammar, which is a real incremental parser. The result is faster, more accurate highlighting — but the grammar files are `.scm` queries, not TextMate JSON patterns.

### Settings location

VS Code Dart/Flutter settings live in `settings.json` under `dart.*` and `flutter.*` keys. Zed settings for the extension live in your Zed `settings.json`:

```json
{
  "languages": {
    "Dart": {
      "tab_size": 2,
      "format_on_save": "on"
    }
  }
}
```
```

- [ ] **Step 4: Verify all three docs files exist**

```bash
ls -1 README.md CLAUDE.md docs/MIGRATION.md
```

Expected: all three listed with no errors.

- [ ] **Step 5: Commit**

```bash
git add README.md CLAUDE.md docs/MIGRATION.md
git commit -m "docs: add README, CLAUDE.md, and VS Code migration guide"
```

---

## Task 8: Final push

**Goal:** Push all Sprint 1 commits to the remote, rewriting what was there before.

---

- [ ] **Step 1: Verify local state**

```bash
git log --oneline
```

Expected (newest first):
```
<sha> docs: add README, CLAUDE.md, and VS Code migration guide
<sha> ci: add GitHub Actions build and lint workflow
<sha> feat: add Dart tree-sitter grammar queries (highlights, brackets, indents, outline)
<sha> feat: add Dart language config (tab_size=2, path_suffixes=[dart])
<sha> feat: add FlutterExtension LSP stub wiring dart language-server
<sha> feat: add extension.toml with dart grammar and LSP registration
<sha> chore: project foundation — gitignore, license, Cargo.toml
<sha> docs: add scaffold design spec for Zed Flutter extension
<sha> Initial commit
```

- [ ] **Step 2: Verify WASM still builds cleanly**

```bash
cargo build --target wasm32-wasip1 --release
```

Expected: success (no errors).

- [ ] **Step 3: Force-push to remote**

```bash
git push --force-with-lease origin main
```

`--force-with-lease` is safer than `--force`: it rejects the push if someone else pushed to the remote since your last fetch, preventing accidental overwrites.

- [ ] **Step 4: Verify on GitHub**

Open `https://github.com/Iambahati/zed-flutter` and confirm:
- All files are present in the repository
- GitHub Actions CI is running (orange dot) or has passed (green check) on the latest commit
- The README renders correctly on the repo home page

---

## Self-Review

**Spec coverage check:**

| Spec requirement | Task |
|---|---|
| `Cargo.toml` | Task 1 |
| `extension.toml` | Task 2 |
| `src/lib.rs` | Task 3 |
| `languages/dart/` (all .scm + config.toml) | Tasks 4, 5 |
| `.gitignore` | Task 1 |
| `README.md` | Task 7 |
| `LICENSE` | Task 1 |
| GitHub Actions CI/CD | Task 6 |
| `CLAUDE.md` | Task 7 |
| `docs/MIGRATION.md` | Task 7 |
| Sprint plan | Task 7 (CLAUDE.md) |
| Force push | Task 8 |
| Grammar SHA pinned | Task 2 |
| No Co-Authored-By in commits | All tasks ✓ |

All spec requirements covered. No gaps.
