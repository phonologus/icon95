# icon95

> **Retired (2026-12-12).** icon95's work is now done in
> [Gcon](https://github.com/phonologus/gcon)'s own tree, from v0.14.0:
> `./build.sh --gicon` builds **gicon**, an implementation of Icon 9.5
> and nothing else, with the same runtime, display servers and tools
> as icon95 and Icon's own help and documentation. One source, so Icon
> 9.5 and Gcon are built, tested and fixed together. Gcon itself
> builds and runs `.icn` files as Icon 9.5 exactly too, and its editor
> extensions serve them as the language Icon. This repository is
> archived and kept for reference; its last release is v1.0.8.

icon95 is an implementation of the [Icon](https://www.cs.arizona.edu/icon/)
programming language, version 9.5, written in C. It has a translator,
a virtual machine and several graphics display servers. One script builds
everything for your platform, and there is no `make Configure` step.
icon95:

- **Runs Icon 9.5 programs unchanged.** They give iconx's output on Icon's
  own test suite, and the Icon Program Library runs, graphics included.
- **Runs two to three times as fast** as iconx: Icon's and Jcon's benchmark
  programs in 0.48 of its time, the Benchmarks Game's problems in 0.35,
  and co-expressions hundreds of times faster
  ([Performance](doc/performance.md)).
- **Draws natively:** Cocoa on macOS, Wayland and X11 elsewhere, a
  portable SDL3 server, and a headless one for pictures without a screen.
- **Comes with modern tools:** one `icon95` command that runs, builds,
  formats and checks programs, serves as a language server, and carries
  its own manual and documentation.
- **Serves Arizona Icon's programmers:** the compiler, `icon95 vet`, the
  language server and the tree-sitter grammar take Icon 9.5 as it is.
  icon95's [editor support](doc/editors.md) (Zed, VS Code, any
  language-server client) works for plain Icon 9.5 programs.

```
$ cat hello.icn
procedure main()
   every write("Hello, " || ("world" | "Icon") || "!")
end
$ icon95 run hello.icn
Hello, world!
Hello, Icon!
```

## Quick start

You need a C compiler. For graphics, `./build.sh` builds the platform's
own display servers: on macOS the Cocoa one, which needs nothing more;
elsewhere the Wayland and X11 ones, where their libraries are installed
(on Debian and Ubuntu, `libwayland-dev wayland-protocols
libxkbcommon-dev libfontconfig-dev` for Wayland, and `libx11-dev` for
X11; `libX11-devel` on Fedora). icon95-vm uses Wayland's where there is a
compositor, else X11's. Without either, everything but windowing works:
programs can still draw non-interactively on hidden canvases.

```sh
git clone https://github.com/phonologus/icon95
cd icon95
./build.sh                          # builds into the checkout; no network
export PATH=$PWD/bin:$PATH          # the only set-up needed
icon95 run hello.icn
```

- On **macOS**, install the Xcode Command Line Tools.
- `./build.sh --withX11` builds the X11 server instead (on macOS under
  XQuartz), for Arizona Icon's exact pictures; `--withSDL` the portable
  SDL3 server, which needs SDL3's development files (`brew install sdl3`;
  on Linux, the packages are listed in `graphics/linux-packages.txt` for
  Debian and Ubuntu, `graphics/linux-packages-fedora.txt` for Fedora).
  [Graphics](doc/graphics.md) says more.

```sh
icon95 run prog.icn [args]            # translate and run; nothing is written
icon95 build prog.icn                 # write ./prog, a runnable program
icon95 fmt -w *.icn                   # format sources in place
icon95 vet prog.icn                   # report likely mistakes
icon95 lsp                            # language server, for your editor
icon95 help [command | topic]         # the manual
icon95 doc [name]                     # the documentation, in your browser
```

## Documentation

`icon95 doc` opens the documentation of the icon95 you have built in your
browser, and `icon95 help` is the manual of the commands. The same pages
are here, in [doc](doc/index.md):

- [Getting started](doc/start.md) and [editors](doc/editors.md)
- [Differences from Icon 9.5](doc/differences.md),
  [graphics](doc/graphics.md)
- [Performance](doc/performance.md) and
  [how icon95 is checked](doc/checking.md)
- [Internals](doc/internals/index.md): the built program, the
  instructions, the virtual machine, C functions and the graphics
  protocol

Working on icon95 itself: [DEVELOPMENT.md](DEVELOPMENT.md)
(building, testing, releases) and Gcon's [design/design.md](https://github.com/phonologus/gcon/blob/trunk/design/design.md)
(the decisions and their reasons).

## Benchmarks

Two suites come with icon95 for comparing implementations of Icon like
for like. Their programs are plain Icon 9.5, one file each; every
output is checked; and any implementation can be added to the table.

- `vm/tests/bmark.sh`: Icon's own five benchmarks (concord, deal,
  ipxref, queens, rsg, from Icon 9.3's `tests/bench` by way of Jcon) and
  two applications from Jcon, at sizes for today's machines; with
  `-unicon`, the five at the sizes and on the inputs of Unicon's suite.
- `vm/tests/shootout.sh`: nine problems of the
  [Computer Language Benchmarks Game](https://benchmarksgame-team.pages.debian.net/benchmarksgame/),
  written for icon95 from the problems' descriptions, each one's output
  matching the one the Benchmarks Game publishes.

### Running them

From the top of the checkout (they need a C compiler, and build icon95
themselves):

```sh
vm/tests/bmark.sh                 # Icon's five and two of Jcon's programs
vm/tests/bmark.sh -unicon         # Icon's five at Unicon's sizes, on its inputs
vm/tests/shootout.sh              # the nine Benchmarks Game problems
vm/tests/shootout.sh -list        # their names, and what each exercises
vm/tests/shootout.sh binarytrees  # one of them
```

Each program's output is checked against Arizona iconx's, by checksum,
and then timed: wall-clock seconds, the best of three. Besides icon95,
the scripts run iconx where they find it (`ICONBIN` naming a directory
holding `icont` and `iconx`, or a clone of
[Arizona's sources](https://github.com/gtownsend/icon) beside this one,
which they build), and Jcon where `JCONT` names its `jcont`.

### Adding your implementation

To time another implementation of Icon beside these, name its compiler
after `-with`, then the test:

```sh
vm/tests/shootout.sh -with unicon binarytrees
```

The script builds and runs `binarytrees.icn` with each system, checks
each one's output, and adds a column for the new system, named after
its compiler:

```
program          iconx s    icon95 s  unicon s icon95/iconx unicon/iconx
binarytrees        0.358     0.195     0.454      0.55      1.27
```

Leave out the test to run them all. Flags the compiler needs go in
quotes with it (`-with 'unicon -s'`), and a compiler that is not on
your `PATH` is given by its path (`-with ~/unicon/bin/unicon`). It is
expected to build a program it can run as icont does,
from `-o PROGRAM FILE.icn`, as Unicon's, Jcon's and icon95's do (`-with 'icon95 build'`);
the scripts' headers say how to describe one that builds otherwise.
`-with` may be given more than once, and `-no NAME` leaves out one of
the defaults (`-no icon95`, say). A system that cannot build a program,
or whose output differs, gets a `-` and a message saying why. All of
this works for `bmark.sh` too. Object Icon's `oit` works as well, once
its `paths.sh` is sourced: `shootout.sh` adds the two lines its dialect
needs, and `bmark.sh`, whose programs use keywords it lacks, leaves it
out.

Current results, including Jcon on
OpenJDK 25, Unicon 13.3 and Object Icon, are in [Performance](doc/performance.md)
(`icon95 doc performance`).

## Licence

icon95 is under the MIT licence; see [LICENSE](LICENSE). The Icon Program
Library in `lib/ipl` is in the public domain; [NOTICE](NOTICE)
reproduces the copyright notices on the card bitmaps in
`lib/ipl/gprocs/cardbits.icn`, as a precaution. The display servers'
vendored fonts and stb_truetype (`deps/fixed`, `deps/stb`) are in the
public domain. The benchmarks in `vm/tests/bmark` are
Jcon's, under its notice (`vm/tests/bmark/COPYRIGHT`), and two public-domain
inputs of Unicon's suite (`vm/tests/bmark/README`).
