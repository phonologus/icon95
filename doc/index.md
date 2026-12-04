# icon95 documentation

icon95 is an implementation of the [Icon](https://www.cs.arizona.edu/icon/)
programming language, version 9.5, written in C: a translator, a virtual
machine and a graphics display server, with modern tools in one `icon95`
command. Icon 9.5 programs run unchanged, about twice as fast as under
iconx, and graphics draw natively (Cocoa on macOS, Wayland or X11
elsewhere), not only through X11.

This is the documentation of the icon95 you have installed. `icon95 doc`
opens it in your browser; `icon95 doc NAME` opens one page, and `icon95 doc
-text NAME` prints it. Served by `icon95 doc`, every example program can
be edited and run where it stands.

## Using icon95

- [Getting started](start.md): building icon95, the root, running and
  building programs
- [Editors](editors.md): the language server, and the Zed and VS Code
  extensions
- [Doc comments](comments.md): documenting your own procedures, for
  `icon95 doc` and your editor
- [The commands](help/index.md): `icon95 help` and a page for each command

## The language

- [Differences from Icon 9.5](differences.md): what icon95 changes
- [Graphics](graphics.md): the display server, fonts, images and keys
- [Environment variables](help/environment.md)
- [Where linked files are found](help/library.md)
- [The reference](ref/index.md): the built-in functions and keywords

## The library

- [The Icon Program Library](ipl/index.md): Arizona's library, shipped
  so that Icon programs run unchanged: each file's documentation and
  source

## About icon95

- [Performance](performance.md): measurements against iconx
- [How icon95 is checked](checking.md), its history and licence

## Internals

- [How icon95 is built](internals/index.md): the parts and how they meet
- [The built program](internals/program.md): the file `icon95 build`
  writes
- [The instructions](internals/instructions.md): icon95-vm's instruction
  set
- [The virtual machine](internals/vm.md): values, frames, generators,
  co-expressions and the collector
- [C functions](internals/loadfunc.md): `loadfunc` and the C interface
- [The graphics protocol](internals/protocol.md): between icon95-vm and the
  display server
