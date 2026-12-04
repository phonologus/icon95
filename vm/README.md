# icon95-vm

The virtual machine for icon95, in C. icon95 translates Icon 9.5 programs
to its bytecode; this VM runs that bytecode. It is the counterpart of
iconx to icon95's icont.

**Status: running programs.** `icon95-vm prog args...` runs a program icon95
has built (`icon95 build`), with iconx's results on icon95's program tests
and Icon's own suite; `icon95-vm -dis prog` lists one (`icon95 dis` calls
it). Memory is managed by a precise mark-and-sweep collector. It has
every Icon 9.5 function, including `loadfunc`: C functions written to
9.5's `icall.h` (`include/icall.h`) recompile unchanged. Graphics goes
to icon95's display server (`../graphics`). See
Gcon's [design/design.md](https://github.com/phonologus/gcon/blob/trunk/design/design.md) for why the VM is in C and how it is
built.

## Building

    ./build.sh

needs only a C compiler (C11, with the computed-goto extension that GCC
and Clang provide), and leaves `bin/icon95-vm`. `$CC` and `$CFLAGS` are
used if set.

## Using it with icon95

icon95-vm is part of icon95, and icon95's `build.sh` installs it in the
root's `libexec`. To install it in another root:

    tools/install.sh [icon95-root]

copies `bin/icon95-vm` to that root's `libexec` (by default this
checkout's), where `icon95 run`, and so every program icon95 builds, finds
it and hands programs to it. `ICON95VM` overrides the choice (a path to a
icon95-vm); `icon95 env` shows it. icon95-vm can also be run directly on a
built program:

    icon95-vm [-progname name] program [argument ...]

## Testing

The tests need icon95 (built from this checkout, `..`, or `$ICON95`) and
the Icon sources beside the checkout (`../../icon`); building icon95-vm
needs neither.

    tests/programs.sh

runs icon95's program tests (`tests/programs`, expected results recorded
from iconx).

    tests/conformance.sh

runs Icon's own suite (`../../icon/tests/general`) as its `Test-icon`
does and compares with iconx's output; `tests/conformance.txt` lists
the tests that pass.

    tests/expected.sh

runs the reference tests and the IPL's programs (`../icon/tests/general`,
`../icon/ipl/progs`) and compares output, messages and exit status with
their recorded runs in `tests/expected/` (recorded from icon95's Go VM
while it was the reference; see `tests/expected/README`).

    tests/damage.sh tests/programs/arith.icn

checks every truncation and every changed byte of a built program:
icon95-vm, built with the address and undefined-behaviour sanitizers,
must report each exactly as the root's icon95-vm does.

    tests/cfuncs.sh

builds the IPL's C functions (`../icon/ipl/cfuncs`) against
`include/icall.h` and checks them through `loadfunc`, and compares with
iconx when it can.

    tests/graphics.sh

draws on a hidden canvas through the display server and compares with
`tests/graphics.std`.

    tests/window.sh

opens real windows (briefly; it needs a display), with keystrokes and
clicks scripted through the display server, and compares each
program's output with the expected (`tests/window/`).

    tests/ref.sh

runs icon-sdl's reference drawing programs and compares their images
with unmodified Icon's under X11 (`tests/ref/expected`), within each
server's tolerances (`tests/ref/tolerance`, `tolerance-x11`, ...).

    tests/arizona.sh [prog.icn ...]

runs graphics programs (by default the ones icon95 ships, `../lib/ipl`)
under icon95 (with its X11 server) and under Arizona Icon's own iconx,
built with X11 from `../icon` (`../tools/arizona/build.sh`), on a
private Xvfb, and compares their output and exit status; without
Arizona's tree or Xlib it does nothing.
`tests/bench.sh` times micro-benchmarks on icon95-vm and iconx, and
`tests/strbench.sh` string and cset operations on a 1,000-byte subject,
and `tests/bmark.sh` whole programs, Jcon's benchmarks (`tests/bmark`,
under Jcon's notice), with iconx and Jcon (`JCONT`) where found, checking
their output against `tests/bmark/sums`, recorded from iconx; `-unicon`
runs Icon's five at the sizes and with the inputs of Unicon's suite.
`tests/shootout.sh` runs nine Benchmarks Game problems written for icon95
(`tests/shootout`), checked against the outputs the Benchmarks Game
publishes (`sums.ref`) and iconx's (`sums`), timed beside iconx and Jcon.
Both take any other implementation with `-with NAME BUILD RUN` and drop
a default with `-no NAME` (`tests/benchlib.sh`, which they share).

`src/gen_tables.c` holds the names of icon95's operations and built-ins;
it was generated from Gcon's Go reference and is maintained by hand.
`src/unicode.c`, which characters are printable (for images), is
generated from the Unicode Character Database by `tools/mkunicode.sh
VERSION` (with `tools/mkunicode.c`), run when moving to a new Unicode
version.

## Licence

MIT; see [LICENSE](LICENSE). Code taken from the reference
implementation of Icon (public domain) is marked where it is used.
