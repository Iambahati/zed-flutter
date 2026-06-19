# VS Code → Zed Migration Guide

This document maps features from the [Dart VS Code extension](https://github.com/Dart-Code/Dart-Code) and [Flutter VS Code extension](https://github.com/Dart-Code/Dart-Code) to their Zed equivalents.

## Feature Status

| VS Code Feature | Zed Status | Sprint | Notes |
|---|---|---|---|
| Dart syntax highlighting | Available | 1 | tree-sitter-dart grammar |
| Dart Analysis Server (LSP) | Available (stub) | 1 | `dart language-server` via PATH |
| Auto-complete | Via LSP | 1 | Zed handles LSP completions natively |
| Go-to-definition | Via LSP | 1 | |
| Hover documentation | Via LSP | 1 | |
| Inline diagnostics | Via LSP | 1 | |
| `dart format` on save | Via LSP | 1 | Enable in Zed settings |
| Dart SDK auto-install | Planned | 2 | Currently requires `dart` on PATH |
| `language_ids` LSP mapping | Planned | 2 | Aligns Zed language names with LSP |
| Hot reload | Planned | 3 | Flutter-specific Zed task |
| Flutter device picker | Planned | 3 | Zed slash command |
| `flutter run` task | Planned | 3 | |
| `pub get` / `pub upgrade` | Planned | 3 | |
| Debugger (DAP) | Future | 4 | Blocked on Zed DAP extension API |
| Flutter DevTools integration | Future | 4+ | |
| Test runner UI | Future | 4+ | |
| Widget inspector | Future | TBD | Requires Zed custom panel API |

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
