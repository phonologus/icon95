# Getting started

## Building icon95

You need a C compiler. For windows, `./build.sh` builds the platform's
own display server: on macOS the Cocoa one, which needs nothing more;
elsewhere the X11 one, which needs Xlib (`libx11-dev` on Debian and
Ubuntu, `libX11-devel` on Fedora). Without either, everything but
windows works, drawing on hidden canvases included.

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
  [Graphics](graphics.md) says more.

Builds never use the network: the SDL server's libraries and the
Unicode database are in the checkout, pinned by their SHA-256.

## The root

The checkout becomes a *icon95 root*, in the way a Go checkout is a
GOROOT: it holds the `icon95` command (`bin`), the runtime and display
server (`libexec`), the Icon Program Library (`lib/ipl`) and this
documentation (`doc`). `icon95` finds the
root from its own location, so you don't need `ICON95ROOT` or any other
variable. `icon95 env` shows where icon95 looks.

The Icon Program Library is part of the root: `link graphics` just
works. `IPATH` and `LPATH` still add directories to search, as with
icont; [where linked files are found](help/library.md) has the details.

## Running and building programs

```sh
icon95 run prog.icn [args]            # translate and run; nothing is written
icon95 build prog.icn                 # write ./prog, a runnable program
icon95 fmt -w *.icn                   # format sources in place
icon95 vet prog.icn                   # report likely mistakes
icon95 lsp                            # language server, for your editor
icon95 help [command | topic]         # the manual
icon95 doc [name]                     # this documentation
```

No `.u1` or `.u2` files are written anywhere: programs are linked from
source each time, which takes a few milliseconds. A built program is
one executable file, which runs on the root's runtime.

```
$ cat hello.icn
procedure main()
   write("h", uchar(233), "llo, wörld: ", *"wörld", " bytes")
end
$ icon95 run hello.icn
héllo, wörld: 6 bytes
```

Each command has a page: [icon95 help](help/index.md) lists them.
