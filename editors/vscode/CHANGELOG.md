# Changelog

## 1.0.8

No change to the extension. With icon95 v1.0.8, a release of fixes
found on Haiku: SDL's windows appear there, and `./build.sh` builds the
SDL server by default; the classic font families fall back to `sans`,
`serif` and `typewriter` where the system lacks them; drawing that no
event wait follows is shown; a program's own resize, reported late by
the window system, no longer cuts the canvas; the IPL's `fpoll`
compiles on Haiku.

## 1.0.7

No change to the extension. With icon95 v1.0.7, a release of fixes for
Haiku: the Wayland display server needs no `memfd_create`, `icon95 run`
of source needs no `/dev/fd`, and the X11 and Wayland servers link
libnetwork there.

## 1.0.6

No change to the extension. With icon95 v1.0.6, a release of one fix:
`{}` and `()` vanish where icont takes them for an omitted expression
(`else {}`, `[{}]`, `f({})`, `{}(...)`).

## 1.0.5

No change to the extension. With icon95 v1.0.5, a release of fixes:
memory a program gives up is freed (closed windows, with their
clones, contexts and canvases; closed files' buffers).

## 1.0.4

No change to the extension. With icon95 v1.0.4, a release of one fix:
icon95-vm builds without warnings under GCC 16 (`-Wclobbered`).

## 1.0.3

No change to the extension. With icon95 v1.0.3, a release of one fix:
`icall.h`'s `ArgExternal` compiles.

## 1.0.2

No change to the extension. With icon95 v1.0.2, a release of fixes:
`collect()` collects, vib's prototypes build, and the runtime is clean
under glibc's sanitizers.

## 1.0.1

No change to the extension. With icon95 v1.0.1, whose runtime drops
the inert code it kept from Gcon (usets, ksets, steps, graphemes and
terminal widths) and the Unicode Character Database it needed; Icon
programs run as before.

## 1.0.0

First release, with icon95 v1.0.0: Icon 9.5 exactly, as Gcon's pure
Icon edition. Highlighting from a TextMate grammar of Icon 9.5's syntax
and built-in functions, and `icon95 lsp`: diagnostics and `icon95 vet`
warnings, hover with the reference's entries, go to definition,
references, highlights, completion, signature help, rename and
formatting with `icon95 fmt`. Forked from Gcon's extension at v0.9.1,
without Gcon's additions (uset literals, `$"..."` strings and their
escapes, the setting that warned of them); Gcon's earlier history is in
its own repository.
