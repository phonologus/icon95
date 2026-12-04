# Editor support

Editor support for Icon as icon95 reads it, around icon95's language server,
`icon95 lsp`:

| Path | Contents |
|---|---|
| `tree-sitter-icon95/` | the tree-sitter grammar: Icon 9.5 ([README](tree-sitter-icon95/README.md)) |
| `zed/` | the Zed extension: the grammar's highlighting and outline, and `icon95 lsp` ([README](zed/README.md)) |
| `vscode/` | the VS Code extension: a TextMate grammar, and `icon95 lsp` ([README](vscode/README.md)) |
| `gen.sh` | writes icon95's built-in function names, from `../src/builtin.inc`, into the highlight queries |
| `test.sh` | tests all three |

All three are forks: of [tree-sitter-icon](https://github.com/phonologus/tree-sitter-icon)
and of [icontools](https://github.com/phonologus/icontools)' extensions,
which serve Arizona Icon with icontools' `iconls`. Install icon95's or
icontools' extension, not both: they both claim `.icn` files.

None of this is needed to build or use icon95, and `../build.sh` does not
build it: the extensions are written in their editors' languages (Rust
for Zed, TypeScript for VS Code), and building them needs those
toolchains. The grammar's generated parser is committed, so building it
needs only a C compiler (editors do that themselves).

Any other editor with a language-server client can run `icon95 lsp`
(over standard input and output); its initialization option is `ipath`
(a list of more directories for `link`).
