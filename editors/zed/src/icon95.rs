//! Zed extension for Icon as icon95 reads it: starts icon95's language server,
//! `icon95 lsp`.
//!
//! icon95 is found on the PATH of the project's shell environment, unless
//! Zed's settings give its path:
//!
//! ```json
//! "lsp": {
//!   "icon95": {
//!     "binary": { "path": "/path/to/icon95/bin/icon95", "arguments": ["lsp"] },
//!     "initialization_options": { "ipath": ["/path/to/lib"] }
//!   }
//! }
//! ```
//!
//! `binary.arguments`, if given and not empty, replace the default
//! `["lsp"]`. But when the settings give `binary.path`, Zed runs that
//! binary itself, with the settings' arguments (none unless given),
//! without calling this extension: so a path needs `"arguments":
//! ["lsp"]` beside it (the README says so). Seen in Zed's log, 2026-11.

use zed_extension_api::{self as zed, settings::LspSettings, LanguageServerId, Result};

const SERVER: &str = "icon95";

struct Icon95Extension;

impl zed::Extension for Icon95Extension {
    fn new() -> Self {
        Icon95Extension
    }

    fn language_server_command(
        &mut self,
        _language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<zed::Command> {
        let binary = LspSettings::for_worktree(SERVER, worktree)
            .ok()
            .and_then(|s| s.binary);
        let path = binary
            .as_ref()
            .and_then(|b| b.path.clone())
            .or_else(|| worktree.which("icon95"))
            .ok_or_else(|| {
                "icon95 not found on PATH: build it (https://github.com/phonologus/icon95, \
                 ./build.sh) and put its bin directory on your PATH, \
                 or set lsp.icon95.binary.path in Zed's settings"
                    .to_string()
            })?;
        let args = binary
            .as_ref()
            .and_then(|b| b.arguments.clone())
            .filter(|a| !a.is_empty())
            .unwrap_or_else(|| vec!["lsp".to_string()]);
        let mut env = worktree.shell_env();
        if let Some(extra) = binary.and_then(|b| b.env) {
            env.extend(extra);
        }
        Ok(zed::Command {
            command: path,
            args,
            env,
        })
    }

    fn language_server_initialization_options(
        &mut self,
        _language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Option<zed::serde_json::Value>> {
        Ok(LspSettings::for_worktree(SERVER, worktree)
            .ok()
            .and_then(|s| s.initialization_options))
    }
}

zed::register_extension!(Icon95Extension);
