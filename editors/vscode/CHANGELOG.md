# Changelog

## 0.9.1

With icon95 v0.9.1, a faster collector; the extension is unchanged.

## 0.9.0

With icon95 v0.9.0: the grammars take icon95's new literals, `$'...'` (a
uset) and `$"..."` (a string), and their `\[hex]` escapes; `u'...'`,
`\u` and `\U` are no longer icon95's. The language server's semantic
tokens mark icon95's built-ins where a file links `utf8` or `unicode`,
completes and documents the procedures of icon95's library modules a
file links, and hovers show the reference's entries, now the text of
the Icon books; `icon95 lsp fetch-docs` is gone.

## 0.8.2

With icon95 v0.8.2: highlighting is Icon 9.5's. The grammar colours only
Icon 9.5's built-in functions; icon95's (`uchar`, `uclass`, `uord`,
`uset`, `uvalid`) are coloured by `icon95 lsp`'s semantic tokens, only
where a file says `link unicode`. A file without it is coloured, as it
is checked, exactly as Icon 9.5, so the extension serves Arizona Icon's
programs too, and replaces icontools' extension, now retired.

## 0.8.1

With icon95 v0.8.1: the preprocessor's graphics symbol is
`_ICON95_GRAPHICS`, `&features` says "icon95 graphics", and the documents
on the differences from Icon 9.5 are rewritten (no change to the
extension itself).

## 0.8.0

With icon95 v0.8.0, which is Icon 9.5, with Unicode by `link unicode`
per file: the grammar takes `\uXXXX` and `\UXXXXXX` as escapes, and
`..` as a range, in uset literals only (in a string or cset they are
9.5's: `\u` is the letter `u`, `..` two dots); `uclass` is highlighted
as a built-in; the language server labels the Unicode built-ins
"(link unicode)" and offers them only in a file that links it.

## 0.7.0

With icon95 v0.7.0: faster bit operations and reading of binary data,
subscripts that are only read made values, large integers as large as
memory allows, and `iand`, `ior` and `ixor` of large integers correct
where iconx is not (no change to the extension itself).

## 0.6.5

With icon95 v0.6.5: faster real arithmetic, division and remainder, icon95
built on systems it does not know by name (Haiku), and a built program
running on the icon95-vm it was built with (no change to the extension
itself).

## 0.6.4

With icon95 v0.6.4: Object Icon among the benchmarks' implementations, and
the performance documentation set out by implementation (no change to
the extension itself).

## 0.6.3

With icon95 v0.6.3: benchmark suites anyone can rerun on any Icon (no
change to the extension itself).

## 0.6.2

With icon95 v0.6.2, which runs programs faster: Jcon's benchmark programs
in 0.45 of the time iconx takes, where v0.6.1 took 0.74 (no change to
the extension itself).

## 0.6.1

With icon95 v0.6.1, whose X11, Cocoa and Wayland display servers now take
a closed dialog off the screen (no change to the extension itself).

## 0.6.0

With icon95 v0.6.0: a native Wayland display server, Linux built and
tested throughout, antialiasing as an attribute, outline fonts by
stb_truetype, `Font` naming the font found, and the Icon Program
Library's sources in the documentation. The language server keeps each
document's program between edits and frees it: far less memory and
time over a long session (no change to the extension itself).

## 0.5.0

With icon95 v0.5.0, whose graphics have native display servers: Cocoa on
macOS (antialiased, at the display's scale) and X11 elsewhere (Arizona
Icon's own pictures), built by default for the platform (no change to
the extension itself).

## 0.4.2

With icon95 v0.4.2, whose `\U` escape takes exactly 6 hex digits (as `\u`
takes exactly 4); the grammar highlights it so. `icon95 doc` now serves in
the background, and its help pages link to each other and to the rest
of the documentation.

## 0.4.1

With icon95 v0.4.1, whose `icon95 doc` serves the documentation, with
runnable examples (no change to the extension itself).

## 0.4.0

With icon95 v0.4.0, which documents itself (`icon95 help`, `icon95 doc`). The
extension is "Icon (icon95)" now. Hover shows icon95's own reference for
the built-in functions and keywords and for `uclass`, in place of the fetched
Arizona pages (still the fallback where there is no entry), and shows doc
comments formatted by Go's rules (paragraphs, code, lists). The language
server finds linked files in the workspace folders too, and warns of doc
comments that will not read as meant.

## 0.3.1

With icon95 v0.3.1, which is faster (no change to the extension itself).

## 0.3.0

With icon95 v0.3.0: highlights uset literals (`u'...'`) and the new built-ins
`uset`, `uord` and `uvalid` (`utf8valid` renamed); the built-ins `len`,
`readrunes`, `runes` and `bytes` are gone. The language server documents
the additions, reports uset literal errors, follows `link` into icon95's own
library (`lib/icon95`), and warns of a cset and a uset mixed and of a link
to the program's own file.

## 0.2.0

With icon95 v0.2.0: highlights icon95's new built-in `readrunes`, and the
language server documents it and `reads`, which now reads bytes.

## 0.1.0

First release, forked from icontools' Icon extension: highlighting with
icon95's additions, and icon95's language server (diagnostics and vet
warnings, hover, definition, references, completion, signature help,
rename, formatting).
