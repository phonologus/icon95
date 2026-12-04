# Icon (icon95) for Zed

Icon language support for [Zed](https://zed.dev), as icon95 reads Icon:
syntax highlighting (with the built-ins), outline and bracket matching, from
the grammar in `../tree-sitter-icon95`, and icon95's language server, `icon95 lsp`:
diagnostics and `icon95 vet` warnings, hover with documentation, go to
definition, find references, completion, signature help, rename and
formatting with `icon95 fmt`.

It is a fork of icontools' Icon extension, which runs icontools'
`iconls`. The two both claim `.icn` files: install one or the other.

## Setup

Build icon95 and put its `bin` on your PATH (see the
[quick start](https://github.com/phonologus/icon95#quick-start)); the
extension runs `icon95 lsp`. Then install this extension: in Zed, run
`zed: install dev extension` and choose this directory (`editors/zed`).
Zed builds it, which needs Rust installed through rustup.

To format with `icon95 fmt` when saving, turn on format-on-save for Icon
in Zed's `settings.json` (Zed's default is off, and an extension cannot
change that). `editor: format` works without it. Files with syntax
errors are not formatted.

```json
"languages": {
  "Icon": { "format_on_save": "on" }
}
```

Optional settings:

```json
"lsp": {
  "icon95": {
    "binary": {
      "path": "/path/to/icon95/bin/icon95",
      "arguments": ["lsp"]
    },
    "initialization_options": {
      "ipath": ["/path/to/more/libraries"]
    }
  }
}
```

- `binary.path`: the `icon95` to run, if it is not on your PATH. Give
  `binary.arguments` as `["lsp"]` with it: Zed runs a binary named in
  the settings itself, with the settings' arguments, without asking the
  extension, so without them it runs plain `icon95`, which prints its
  usage, and the server fails to start. Or leave `binary` out and put
  icon95's `bin` on your PATH: then the extension supplies `lsp`.
- `ipath`: more directories in which to find linked files' sources.
  icon95 already searches the current directory, `IPATH` and its own Icon
  Program Library.

## Development

`extension.toml` pins the grammar at a commit of this repository
(`editors/test.sh` checks that it is the current grammar). Zed fetches
the pinned commit from GitHub; to try a grammar that is not pushed yet,
point `repository` at the checkout, as `file:///path/to/icon95`, for the
time being.
