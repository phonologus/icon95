# Development

```sh
./build.sh
```

builds icon95 into the repository, which is a icon95 root (`lib/ipl`), so
that icon95 finds the library (`icon95 env`): `bin/icon95`, and icon95-vm and
the display server into `libexec`. The C is C11 with the GCC and Clang
extensions already used (computed goto), `-Wall -Wextra` clean, and
uses libc only; test under the address and undefined-behaviour
sanitizers (with `ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1`:
icon95, like icont, exits without freeing, and a large integer too large
for memory is error 307, where ASan would abort; expect its warnings
on standard error). Scripts are sh, sed and awk.
`tools/ipl/update.sh` refreshes `lib/ipl` from the reference clone, and
`tools/ipl/patch.sh` then makes icon95's few changes to it (icon-sdl's, for
the SDL backend; it stops if upstream has changed a line it replaces).

## Layout

| Path | Purpose |
|---|---|
| `src/` | the `icon95` command: lexer, parser, preprocessor, name resolution, compiler, driver, `icon95 fmt`, `icon95 lsp` ([src/README.md](src/README.md)) |
| `vm/` | icon95-vm, the runtime ([vm/README.md](vm/README.md)) |
| `graphics/` | icon95-graphics, the display server |
| `lib/ipl` | the Icon Program Library's source (public domain), searched after `IPATH`/`LPATH` |
| `deps/` | vendored data, pinned in `deps/deps.lock`: stb (`deps/stb`) and the fixed fonts (`deps/fixed`); only `deps/update.sh` downloads |
| `tools/icontok` | C driver exposing icont's token stream and parse trees |
| `tools/iconx` | builds the reference icont and iconx; generates expected test output |
| `tools/release.sh` | makes a release: the versioned files, the grammar, Zed's pin, the tag (below, "Releases") |
| `tools/ipl` | copies the IPL into `lib/ipl`, recording `lib/ipl/UPSTREAM`, and makes icon95's changes (`patch.sh`) |
| `editors/` | editor support: the tree-sitter grammar, the Zed and VS Code extensions; not built by `build.sh` ([editors/README.md](editors/README.md)) |
| `doc/` | the documentation, Markdown (`icon95 doc`; below, "Documentation"); `doc/html` is built by `build.sh`, not committed |
| `tools/embed.sh` | writes the files icon95 carries inside itself: the help pages, the documentation's stylesheet and script (below, "Help") |
| `bin/`, `libexec/`, `lib/libcfunc.so` | what `build.sh` builds |

icon95 is the Icon 9.5 edition of [Gcon](https://github.com/phonologus/gcon),
whose design notes ([design/design.md](https://github.com/phonologus/gcon/blob/trunk/design/design.md)) record
the decisions and their reasons, and whose tag `go-reference` keeps the
Go it was first written in. The front end was forked from icontools at
commit 9cf9615; syntax facts are in Gcon's
[design/syntax.md](https://github.com/phonologus/gcon/blob/trunk/design/syntax.md).

## The two oracles

Icon's C sources, icont and iconx, are the authority for everything
Icon defines; icon95 itself (its recorded runs and probes) for what icon95
adds (Gcon's design notes, "Two oracles").

Many tests use the Icon sources (<https://github.com/gtownsend/icon>) as
ground truth and as a corpus of real Icon code (its `tests` and the Icon
Program Library). Clone it next to this repository, as `../icon` (or set
`$ICON_SRC` for `vm/tests/conformance.sh`).

## The front end against icont

`tools/icontok` is a small C driver linked with icont's front end: it
prints icont's token stream, or (`-t`) the parse tree icont builds for
each procedure. Its `build.sh` builds it, and icont, in a scratch copy
of the Icon sources (default `$TMPDIR/icontok-build`), so the clone is
never modified. `src/tests/oracle.sh` compares icon95's tokens, trees
(also on randomly damaged copies), preprocessor output (`icont -E`),
semantic diagnostics (`icont -u`) and translation errors (`icont -c`)
with icont's over the corpus.

`src/tests/fmt.sh` and `src/tests/lsp.sh` check `icon95 fmt` and `icon95
lsp` against themselves: golden files recorded from icon95
(`src/tests/fmt/`, `src/tests/lsp/`; rewrite them with `-update`, and
read the difference before committing), and, over the whole corpus,
properties that need no oracle (no crash; formatting keeps the tokens
and is idempotent; every request answered). `src/tests/lit/` holds
probes of icon95's literals, whose diagnostics must be the errors `icon95
build` reports. `src/tests/vet.sh` checks `icon95 vet` the same way
(golden findings for its probes and for the programs it was tuned on;
no crash over the corpus).

## The runtime against iconx

Expected output comes from the reference implementation, never from
icon95 or from hand. `vm/tests/programs/*.icn` are icon95's own test
programs; for each, `FILE.std` is iconx's standard output and
`FILE.exit` its exit status if nonzero (`FILE.dat` is standard input
and `FILE.args` the arguments, if present). After adding or changing a
program, regenerate its expectation:

```sh
tools/iconx/expect.sh vm/tests/programs/NAME.icn
```

`tools/iconx/build.sh` builds icont and iconx in a scratch copy of the
reference tree (default `$TMPDIR/iconx-build`); `expect.sh` calls it.

A known difference in the oracle itself: iconx formats reals with C's
`printf("%.10g")`, and macOS's C library keeps trailing zeros when a
value is an exact tie in exponent form (`1e10+5` prints as
`1.000000000e+10`, where the C standard and glibc give `1e+10`). icon95
follows the standard, so test programs avoid such values.

`vm/tests/conformance.sh` runs Icon's own suite (`icon/tests/general`)
as its `Test-icon` script does, in a copy of that directory, and
compares each program's output with iconx's (`FILE.std`).
`vm/tests/conformance.txt` lists the tests icon95 passes; the test fails
if a listed test fails or an unlisted one passes. After making more
tests pass, `vm/tests/conformance.sh -update`.

`vm/tests/expected.sh` checks the IPL's programs and Icon's suite
against recorded runs (`vm/tests/expected/`); the other runtime tests
are described in [vm/README.md](vm/README.md).

## On Linux

Every suite runs on Linux as on macOS (checked on Debian 13, arm64,
GCC 14). The packages, on Debian: `build-essential pkg-config
libx11-dev libxpm-dev xvfb xfonts-base xfonts-75dpi xfonts-100dpi
xfonts-scalable`, and for the SDL server `libsdl3-dev
libfontconfig-dev fonts-dejavu-core`. Without `DISPLAY` the graphics
tests use the headless server, as icon95-vm does, and `window.sh` says
it has nothing to check; `x11.sh` and `arizona.sh` start their own
Xvfb. The Wayland server needs `libwayland-dev wayland-protocols
libxkbcommon-dev libfontconfig-dev` (and `libdecor-0-dev` for title
bars on GNOME); `vm/tests/wayland.sh` starts its own headless Weston
(`weston`, and `libdecor-0-plugin-1-cairo` for libdecor's windows).
Things Linux showed that macOS does not:

- GCC fuses multiply-adds under `-std=gnu11` on arm64, which moved a
  curve's pixel: icon95-vm is built with `-ffp-contract=off`.
- glibc declares `qsort`'s and `memcpy`'s pointers non-null even for
  no elements, which UBSan enforces; and strict C11 hides POSIX names
  (`strdup`, `M_PI`, `strncasecmp`, `PATH_MAX`).
- ASan checks leaks at exit by default: the tests turn that off, as
  icon95, like icont, exits without freeing.
- Debian's awk is mawk, which cannot parse a long `?:` chain.
- Runs recorded on macOS that show the host (its tools' messages,
  "Macintosh" in `&features`) are marked `NAME.macos` in
  `vm/tests/expected` and skipped elsewhere.

## Warnings

Each new GCC brings warnings of its own, and users build with
whatever compiler their system has: GCC 16 found a `-Wclobbered` in
`run` (2026-12-06) that Apple's clang and Debian's GCC 14 did not.
Before pushing a change to the C,

```sh
tools/gccbuild.sh
```

builds the working tree (copied to a scratch directory; the checkout
is not touched) with `-Werror` under the newest GCC found (`$GCC`,
else the highest `gcc-N` on `PATH`, as Homebrew installs it) and under
`cc`, then compiles icon95-vm's sources under the switch build
(`ICON95VM_SWITCH`). GCC builds the X11 and Wayland servers where
found, not Cocoa (it cannot read Apple's headers): on macOS it needs
XQuartz. Keep Homebrew's GCC current, so that its new warnings reach
us first.

## On other systems

icon95 is plain C and POSIX, so a new system mostly works, but these are
the places that know about systems by name:

- **Finding the running program**, which locates the root and the
  servers beside icon95-vm: macOS's `_NSGetExecutablePath`, Linux's
  `/proc/self/exe`, else `argv[0]` (a path, or searched for on `PATH`):
  `executable` in `src/driver.c`, `selfexe` in `vm/src/gfxproto.c`. The
  fallback serves Haiku, and BSDs without `/proc` mounted.
- **Linking:** `loadfunc` needs icon95-vm's symbols exported (`-rdynamic`
  on ELF systems, `vm/build.sh`); Haiku keeps the sockets in libnetwork
  (`-lnetwork`: icon95, icon95-vm, the servers, `libcfunc.so`).
- **The IPL's C functions** (`lib/ipl/cfuncs`, Arizona's, unchanged):
  `build.sh` leaves out any that does not compile and says so. fpoll
  reads its `FILE`'s buffer as each C library keeps it, and Haiku's
  `FILE` is now opaque (Arizona's own build fails there the same way).

Not by name, but found there: the Wayland server's buffers are
`memfd_create`'s where `<sys/mman.h>` defines `MFD_CLOEXEC`, else
`shm_open`'s, unlinked at once (Haiku, OpenBSD, NetBSD;
`CFLAGS=-DICON95_NOMEMFD` builds that path anywhere, to test it); and
`icon95 run` hands icon95-vm a translated program as an open
descriptor, `-fd N`, not `/dev/fd/N`, which Haiku lacks.

Reported on Haiku (nightly, 2026-11) by Jason Martin, who also found
SDL3 there needed its library directory given (`LDFLAGS`, `CFLAGS`);
the `memfd_create`, `/dev/fd` and the X11 and Wayland servers'
`-lnetwork` on Haiku in 2026-12.

**Haiku's display server is SDL's** (2026-12-11, reproduced in a Haiku
nightly VM): `./build.sh` builds it there by default, and its windows
are Haiku's own, tab and borders. Its `pl_display` answers yes on
Haiku, as on macOS (asking for `$DISPLAY` made every window a hidden
canvas). The Wayland server is not supported on Haiku: Haiku's Wayland
(`wayland_server`) is in-process, and with it the server's windows
have no border (no libdecor) and it crashes, at exit in
`wl_display_disconnect`. Haiku's fonts are Noto and a few others, so
the fontconfig lookup (`graphics/src/fontlinux.c`) maps the classic
families of X and the Mac (Helvetica, Times, Courier, the Lucidas) to
`sans`, `serif` and `typewriter` where the system lacks them.

## Editor support

`editors/test.sh` tests the tree-sitter grammar, the Zed extension and
the VS Code extension (`editors/README.md`), skipping, and saying so, any
part whose tools are missing: the tree-sitter CLI (`npm install` in
`editors/tree-sitter-icon95`), cargo with the `wasm32-wasip2` target, and
the VS Code extension's packages (`npm install` in `editors/vscode`).
`-vscode` adds VS Code's integration tests, which open VS Code. Run it
when touching `editors/`, and after changing the built-in functions
(`editors/gen.sh` carries their names into the highlight queries). After
changing the grammar, commit it and pin that commit in
`editors/zed/extension.toml`: the test checks that the pinned grammar is
the current one.

## Help

`icon95 help`'s pages are the plain text files in `src/help`: `NAME.txt`
is `icon95 help NAME`, and `icon95.txt` the overview, which lists every
command and topic. A command's page starts with its usage, up to the
first blank line, which is what the command prints when misused.
`tools/embed.sh`, run by `build.sh`, compiles them into
`src/helppages.inc`, which is committed, so that whatever compiles
`src/*.c` has it. `src/tests/help.sh` checks that it is current, and the
pages against icon95 and the code: each page as icon95 prints it, the
overview against the pages and the commands, each usage's flags against
the page, and every environment variable the C reads against `icon95 help
environment` or the list below.

## Documentation

`icon95 doc`'s pages are the Markdown files in `doc/` (a page's topic is
its path without `.md`), with `icon95 help`'s pages added as `help/NAME`:
plain text, shown as it is, except that their HTML has links
(`helplinks` in `src/doc.c`): each `icon95 help NAME` to that page, the
overview's lists of commands and topics to theirs, and each `icon95 doc
NAME` to the page `icon95 doc NAME` shows, a reference entry at its place
(`icon95 doc find`, `icon95 doc '&subject'`). So refer to another page as
"icon95 help NAME" or "icon95 doc NAME", on one line; `src/tests/doc.sh`
requires each such name to be a page.
`build.sh` renders them as HTML into `doc/html` (`icon95 doc -build`, not
committed); the stylesheet and search script are `src/doc/style.css`
and `search.js`, embedded by `tools/embed.sh`. `icon95 doc -check` checks
every page; `src/tests/doc.sh` runs it, with golden files of a probe
page (`src/tests/doc/probe.md`) as HTML, text and roff.

The pages are written in a small subset of Markdown, which every
renderer shows in full; `icon95 doc` reports anything else, with its line:

- **Blocks:** `#` to `####` headings (one `#` heading, the title, first);
  paragraphs; lists with `- ` or `1. `, nested one level by indenting to
  the item's text, and paragraphs or code inside an item indented the
  same; fenced code, ```` ``` ```` with an optional language (or `folded
  TITLE`: in HTML a block shown when its title is opened, in text and
  man pages the title alone; the IPL's sources); tables, a
  header row, a `|---|` row, then rows with the same number of cells.
- **Inline:** `` `code` ``, `*emphasis*`, `**strong**`, `[text](target)`,
  and a backslash before punctuation for the character itself (`\*`,
  `\<`).
- **Not:** block quotes, HTML, images, indented code, rules, setext
  headings, `*` or `+` items, reference links, `_` emphasis, tabs
  outside code.
- **Links** between pages are relative paths to `.md` files, with
  `#anchor` for a heading: the heading's text in lower case, spaces as
  `-`, other punctuation dropped (as GitHub's), `-1`, `-2` for repeats.
  `-check` reports a link to a page or heading that does not exist.

## The reference

The reference (`doc/ref`) has a page for each area (`scanning.md`,
`keywords.md`, ...), and on it an entry for each built-in function or
keyword: a `## name` heading (the function's name, or the keyword's
with its `&`), which `icon95 doc NAME` and `icon95 lsp`'s hover find. An
entry, in this order:

1. the synopsis, a plain code block: `find(s1, s2, i1, i2)`, with the
   argument names of `ref/index.md`'s table;
2. what it does, the first sentence a summary: whether it produces one
   result, can fail, or generates;
3. `**Defaults:**`, the value of each argument that may be omitted;
4. `**Errors:**`, the run-time errors an argument of the wrong type
   raises;
5. an example: an `icon` code block that is a whole program, then a
   paragraph `Output:` and a plain code block with exactly what it
   writes; `icon95 doc -test` (and `src/tests/doc.sh`) runs it;
6. `**See also:**`, links to related entries (`[tab](#tab)`).

The facts come from Icon's runtime sources, which are public domain;
`tools/refskel.sh NAME ...` prints a skeleton entry from them (synopsis,
summary, results, defaults through the runtime's macros, errors). The
description is written fresh, in icon95's own words, and never with the
Arizona website's pages or the Icon books open: they are not ours to
copy. Every fact is checked against icon95 itself, by the example and by
trying the cases the entry states.

## Environment variables for development

Not in `icon95 help environment`, which is for users:

| Variable | Read by | Effect |
|---|---|---|
| `ICON95VMSTRESS=n` | icon95-vm (`vm/src/gc.c`) | collect every n allocations, poisoning freed blocks (`&collections` counts these collections too: `programs/keywords` then differs) |
| `ICON95VMDEBUG=gc` | icon95-vm (`vm/src/gc.c`) | a line on standard error for each collection; freed blocks poisoned |
| `ICONSDL_TEST_DUMP=dir` | the display servers (`graphics/raster/rcanvas.c`, `graphics/x11/xcanvas.c`, `graphics/cocoa/ccanvas.c`) | write each canvas to dir as a PPM when it is freed and at exit, for comparing runs |
| `ICONSDL_TEST_EVENTS=script` | icon95-graphics (`graphics/src/plat.c`, `graphics/x11/xplat.c`, `graphics/cocoa/cplat.m`, `graphics/wayland/wplat.c`) | scripted keys, clicks and a close for the first window, for `vm/tests/window.sh` |
| `GRAPHICSSTD`, `REFTOLERANCE` | `vm/tests/graphics.sh`, `ref.sh` | other expected output and tolerances (`vm/tests/x11.sh` and `cocoa.sh` give their servers') |
| `ICON95`, `ICON95SRC` | the test drivers | the icon95 to test, or the checkout to build it from |
| `LSPCOMPLETE=n` | `src/tests/lspsession.c` | completion at every nth position only |
| `VSCODE_TEST_VERSION`, `VSCODE_TEST_CACHE` | `editors/vscode` tests | the VS Code to test with, and where it is cached |

## Releases

Sean chooses each version, by Go's rules: vX.Y.Z, a patch for fixes
alone, a minor version for anything a program must adapt to (while X
is 0). `build.sh` takes icon95's own version from the tag; the editor
extensions and the grammar carry the same version in their own files.
To release, write the `## X.Y.Z` entry in `editors/vscode/CHANGELOG.md`
and commit, put the tag's
message in a file, then

```sh
tools/release.sh vX.Y.Z NOTES          # EDITORS_TEST_FLAGS=-vscode to add VS Code's tests
git push origin trunk vX.Y.Z
```

`release.sh` checks the tree is clean on trunk and the version is after
the last release, writes it into every versioned file (its table lists
them), regenerates the grammar (`tree-sitter generate` copies the
version into `parser.c`), commits, pins that commit for Zed and commits
again, runs `editors/test.sh`, and only then tags. `tools/release.sh
-check` (run by `editors/test.sh`) checks that the versioned files
agree; a new file with a version of its own goes into the table.
