# Editors

icon95's language server, `icon95 lsp`, gives diagnostics as you type
(including `icon95 vet`'s warnings), hover documentation, go to definition,
references, completion, signature help, rename and formatting. The
extensions for Zed and VS Code are in the root's `editors` directory.
Each one runs the `icon95` on your `PATH`, so [build icon95](start.md)
first.

Hovers show the reference's entries (`icon95 doc ref/index`), which come
with icon95: for Icon 9.5's built-ins, the text of *The Icon Programming
Language*'s reference manual, in the public domain.

The editor support is Icon 9.5's: the diagnostics, completion and
highlighting are exactly what Icon 9.5 allows, so it serves Arizona
Icon's programs as well as icon95's. The extensions replace icontools',
which are retired; both claim `.icn` files, so uninstall icontools'
first.

## Zed

You need Rust, installed through [rustup](https://rustup.rs). Zed builds
the extension and the grammar itself.

1. In Zed, open the command palette and run `zed: install dev extension`.
2. Choose the `editors/zed` directory of your icon95 checkout.
3. Optionally, turn on formatting on save in Zed's `settings.json`:

   ```json
   "languages": {
     "Icon": { "format_on_save": "on" }
   }
   ```

Settings such as `ipath` (more directories for linked files) are in
`editors/zed/README.md`.

## VS Code

You need Node.js. The extension is not on the Marketplace, so you build
a package and install it:

```sh
cd editors/vscode
npm install
npm run package                     # writes icon95-1.0.4.vsix
code --install-extension icon95-1.0.4.vsix
```

Formatting on save is on by default for Icon files. The settings
`icon95.path` and `icon95.ipath` are described in
`editors/vscode/README.md`.

## Other editors

Any editor with a language-server client can run `icon95 lsp`, which talks
over standard input and output; [icon95 help lsp](help/lsp.md) has its
flags and options. The tree-sitter grammar is in
`editors/tree-sitter-icon95`.
