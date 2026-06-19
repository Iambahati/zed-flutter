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
3. Build: `~/.cargo/bin/cargo build --target wasm32-wasip1 --release`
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
