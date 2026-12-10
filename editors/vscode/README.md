# Icon (icon95) for Visual Studio Code

Support for the [Icon programming language](https://www.cs.arizona.edu/icon/)
as [icon95](https://github.com/phonologus/icon95) reads it:

- syntax highlighting, with the built-in functions;
- diagnostics as you type: syntax errors, the Icon translator's checks
  (undeclared identifiers, redeclarations, invalid keywords) and
  `icon95 vet`'s warnings of likely run-time errors;
- hover documentation for your procedures, records and globals (from
  their comments) and for built-in functions and keywords;
- go to definition, find references, highlight, rename;
- completion of names in scope, built-ins, `&keywords` and record
  fields;
- signature help;
- formatting with `icon95 fmt`, on save by default.

The language features come from icon95's language server, `icon95 lsp`. The
extension is a fork of icontools' Icon extension, which runs icontools'
`iconls`; the two both claim `.icn` files, so install one or the other.

## Requirements

Build icon95 and put its `bin` on your `PATH` (see the
[quick start](https://github.com/phonologus/icon95#quick-start)), or set
`icon95.path`.

## Installing

The extension is not on the Marketplace. Build a package and install it:

```sh
cd editors/vscode
npm install
npm run package                     # writes icon95-1.0.6.vsix
code --install-extension icon95-1.0.6.vsix
```

## Settings

| Setting | Description |
|---|---|
| `icon95.path` | Path to `icon95` (default: found on the `PATH`). |
| `icon95.ipath` | More directories in which to find the sources of linked files. icon95 already searches the current directory, `$IPATH` and its own Icon Program Library. |
| `icon95.trace.server` | Trace the protocol in the Output panel. |

Format on save, 3-space indentation and spaces are on by default for
Icon files; change them under `"[icon]"` in your settings.

## Unicon

The Unicon extensions also claim `.icn` files (as the `unicon`
language). If both are installed, choose per workspace with, for
example:

```json
"files.associations": { "*.icn": "icon" }
```

## Development

`npm run test:unit` tests the TextMate grammar, which
`scripts/gen-grammar.js` generates with the built-in functions of icon95's
catalogue (`../../src/builtin.inc`). `npm test` also runs the
integration tests in a downloaded VS Code against `../../bin/icon95`;
`VSCODE_TEST_VERSION` and `VSCODE_TEST_CACHE` pick a version and a copy
already downloaded (`test/runTest.ts`). `../test.sh` runs these with the
grammar's and Zed's tests.
