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
