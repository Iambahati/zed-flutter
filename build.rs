fn main() {
    // Only compile the C grammar when targeting the host (for `cargo test`).
    // The WASM build uses the pre-compiled grammars/dart/grammars/dart.wasm instead.
    if std::env::var("CARGO_CFG_TARGET_ARCH").as_deref() == Ok("wasm32") {
        return;
    }

    let src = "grammars/dart/src";

    cc::Build::new()
        .file(format!("{src}/parser.c"))
        .include(src)
        .compile("tree-sitter-dart");

    if std::path::Path::new(&format!("{src}/scanner.c")).exists() {
        cc::Build::new()
            .file(format!("{src}/scanner.c"))
            .include(src)
            .compile("tree-sitter-dart-scanner");
    }
}
