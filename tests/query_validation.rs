use tree_sitter::{Language, Query};

#[link(name = "tree-sitter-dart", kind = "static")]
#[link(name = "tree-sitter-dart-scanner", kind = "static")]
extern "C" {
    fn tree_sitter_dart() -> Language;
}

fn dart() -> Language {
    unsafe { tree_sitter_dart() }
}

macro_rules! assert_query {
    ($file:expr) => {{
        let src = include_str!($file);
        Query::new(&dart(), src).unwrap_or_else(|e| panic!("{} failed to compile:\n{e}", $file));
    }};
}

#[test]
fn highlights_query_compiles() {
    assert_query!("../languages/dart/highlights.scm");
}

#[test]
fn brackets_query_compiles() {
    assert_query!("../languages/dart/brackets.scm");
}

#[test]
fn indents_query_compiles() {
    assert_query!("../languages/dart/indents.scm");
}

#[test]
fn outline_query_compiles() {
    assert_query!("../languages/dart/outline.scm");
}
