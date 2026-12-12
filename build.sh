#!/bin/sh
# build.sh: build icon95 into this checkout, which is a icon95 root:
#
#   libexec/icon95-vm        the runtime (vm/; needs a C compiler)
#   libexec/icon95-graphics  the display server icon95-vm runs: the first named
#                          below, else the platform's own (if it has one)
#   libexec/icon95-graphics-NAME  each display server built (cocoa, wayland, x11, sdl)
#   libexec/icon95-graphics-headless  the server with no display (graphics/headless/;
#                          always built): icon95-vm runs it where the default
#                          server has no display (after the X11 one, if
#                          built: an X session, or ssh -X), or there is none
#   bin/icon95               the command (src/)
#   bin/colrbook ... bin/vib  the programs Arizona builds into its bin
#                          (colrbook colrpick fontpick palette wevents
#                          xgamma vib), built by icon95 from lib/ipl
#   lib/libcfunc.so        the IPL's C functions (lib/ipl/cfuncs)
#   doc/html               the documentation as HTML (icon95 doc -build)
#
#   ./build.sh [--withCocoa] [--withWayland] [--withX11] [--withSDL]
#
# The display servers (Gcon's graphics/design/design.md, "Native display
# servers"). With no flags, the platform's own: Cocoa on macOS, SDL on
# Haiku, else Wayland and X11, each where its libraries are found (Wayland first), else
# none: then programs cannot open windows (hidden canvases still work, by
# the headless server). The flags name the servers to build instead, the
# first being the one icon95-vm runs ($ICON95GRAPHICS names another at run
# time):
#
#   --withCocoa  AppKit, Core Graphics and CoreText (graphics/cocoa/; macOS):
#                antialiased, at the display's scale
#   --withWayland  libwayland-client, xkbcommon, wayland-cursor, and libdecor
#                where found (graphics/wayland/), with icon95's own rasterizer
#                and fontconfig's fonts: antialiased, at the display's scale
#   --withX11    Xlib (graphics/x11/): X's own drawing, Arizona Icon's pixels
#                (on macOS, under XQuartz)
#   --withSDL    the system's SDL3, with icon95's own rasterizer and fonts
#                (graphics/; needs SDL3, and fontconfig off macOS): portable;
#                built only when named
#
# Builds never use the network. $CC and $CFLAGS are passed on.
set -eu
cd "$(dirname "$0")"
servers=
for a; do
	case $a in
	--withCocoa) servers="$servers cocoa" ;;
	--withWayland) servers="$servers wayland" ;;
	--withX11) servers="$servers x11" ;;
	--withSDL) servers="$servers sdl" ;;
	*)
		echo "usage: ./build.sh [--withCocoa] [--withWayland] [--withX11] [--withSDL]" >&2
		exit 2
		;;
	esac
done
if [ -z "$servers" ]; then
	if sh graphics/cocoa/build.sh -check; then
		servers=cocoa
	elif [ "$(uname -s)" = Haiku ]; then
		# Haiku's own windows are SDL's; its Wayland, in-process,
		# gives windows no border and crashes (design/development.md)
		if sh graphics/build.sh -check; then servers=sdl; fi
	else
		if sh graphics/wayland/build.sh -check; then servers=wayland; fi
		if sh graphics/x11/build.sh -check; then servers="$servers x11"; fi
	fi
fi
mkdir -p bin libexec

vm/build.sh
cp vm/bin/icon95-vm libexec/icon95-vm.new
mv libexec/icon95-vm.new libexec/icon95-vm
echo "built libexec/icon95-vm"

# put_server NAME BIN: the display server NAME, built as BIN; the first is
# libexec/icon95-graphics, the one icon95-vm runs
first=1
put_server() {
	cp "$2" "libexec/icon95-graphics-$1.new"
	mv "libexec/icon95-graphics-$1.new" "libexec/icon95-graphics-$1"
	echo "built libexec/icon95-graphics-$1"
	if [ $first = 1 ]; then
		cp "$2" libexec/icon95-graphics.new
		mv libexec/icon95-graphics.new libexec/icon95-graphics
		echo "libexec/icon95-graphics is icon95-graphics-$1"
		first=0
	fi
}
for s in $servers; do
	case $s in
	sdl)
		if ! sh graphics/build.sh -check; then
			echo "build.sh: --withSDL: no SDL3 (or, but on macOS, fontconfig) found by pkg-config" >&2
			exit 1
		fi
		sh graphics/build.sh >/dev/null || {
			echo "build.sh: --withSDL: the SDL display server did not build (graphics/build.sh)" >&2
			exit 1
		}
		put_server sdl graphics/bin/icon95-graphics
		;;
	wayland)
		sh graphics/wayland/build.sh >/dev/null || {
			echo "build.sh: --withWayland: the Wayland display server did not build (graphics/wayland/build.sh)" >&2
			exit 1
		}
		put_server wayland graphics/bin/icon95-graphics-wayland
		;;
	x11)
		sh graphics/x11/build.sh >/dev/null || {
			echo "build.sh: --withX11: the X11 display server did not build (graphics/x11/build.sh)" >&2
			exit 1
		}
		put_server x11 graphics/bin/icon95-graphics-x11
		;;
	cocoa)
		sh graphics/cocoa/build.sh >/dev/null || {
			echo "build.sh: --withCocoa: the Cocoa display server did not build (graphics/cocoa/build.sh)" >&2
			exit 1
		}
		put_server cocoa graphics/bin/icon95-graphics-cocoa
		;;
	esac
done
# The headless server, always (a C compiler is all it needs): icon95-vm
# runs it where the default server has no display, or there is none, so
# hidden canvases work anywhere (windows cannot be opened there).
sh graphics/headless/build.sh >/dev/null || {
	echo "build.sh: the headless display server did not build (graphics/headless/build.sh)" >&2
	exit 1
}
cp graphics/bin/icon95-graphics-headless libexec/icon95-graphics-headless.new
mv libexec/icon95-graphics-headless.new libexec/icon95-graphics-headless
echo "built libexec/icon95-graphics-headless"
if [ -z "$servers" ]; then
	rm -f libexec/icon95-graphics	# not an earlier build's
	echo "build.sh: no display server of this platform's (Cocoa is macOS's, SDL Haiku's; SDL, Wayland and X11 need their libraries): programs"
	echo "build.sh: cannot open windows, and draw on hidden canvases with the headless server"
	echo "build.sh: (./build.sh --withSDL builds the portable server)"
fi

# The version, by Go's rules for its own: a commit tagged vX.Y.Z is
# vX.Y.Z; a later commit is the pseudo-version vX.Y.(Z+1)-0.DATE-COMMIT,
# which sorts after vX.Y.Z and before the next release (v0.0.0-DATE-COMMIT
# with no release tag behind it); "+dirty" marks uncommitted changes;
# "(devel)" without git.
version="(devel)"
if command -v git >/dev/null 2>&1 && git rev-parse -q --verify HEAD >/dev/null 2>&1; then
	release='v[0-9]*.[0-9]*.[0-9]*'
	if tag=$(git describe --tags --exact-match --match "$release" 2>/dev/null); then
		version=$tag
	else
		when=$(TZ=UTC git log -1 --format=%cd --date=format-local:%Y%m%d%H%M%S)
		commit=$(git rev-parse HEAD | cut -c1-12)
		if tag=$(git describe --tags --abbrev=0 --match "$release" 2>/dev/null); then
			next=$(echo "$tag" | awk -F. '{ printf "%s.%s.%d", $1, $2, $3 + 1 }')
			version="$next-0.$when-$commit"
		else
			version="v0.0.0-$when-$commit"
		fi
	fi
	[ -n "$(git status --porcelain)" ] && version="$version+dirty"
fi
sh tools/embed.sh # src/*.inc: icon95 help's pages, icon95 doc's stylesheet and script
# Haiku keeps the sockets (icon95 doc's server; the IPL's tconnect) in libnetwork
netlibs=
case "$(uname -s)" in Haiku*) netlibs=-lnetwork ;; esac
${CC:-cc} -std=c11 -O2 -Wall -Wextra ${CFLAGS:-} -DICON95_VERSION="\"$version\"" -Ivm/src \
	-o bin/icon95.new src/*.c vm/src/gen_tables.c $netlibs
mv bin/icon95.new bin/icon95
echo "built bin/icon95 ($version)"
# doc/html: the documentation, for icon95 doc. A problem in the pages
# (icon95 doc -check) leaves it unbuilt, and src/tests/doc.sh fails.
if bin/icon95 doc -build; then
	echo "built doc/html"
else
	echo "build.sh: doc/html not built: see the problems above (icon95 doc -check)" >&2
fi

# lib/ipl as tools/ipl/update.sh copied it, with only patch.sh's changes
sh tools/ipl/check.sh || exit 1

# The C functions of the IPL (lib/ipl/cfuncs), as Arizona builds them
# into its bin, into lib/libcfunc.so, against icon95's icall.h; icon95-vm
# puts the root's lib on FPATH, where the IPL's cfunc.icn finds it.
cfuncs="bitcount external files fpoll internal lgconv osf pack ppm process tconnect"
ctmp=$(mktemp -d)
# a function that does not compile here is left out, and said so: fpoll
# reads its FILE's buffer as each C library keeps it, and a library
# it does not know leaves it out
for f in $cfuncs; do
	if ! ${CC:-cc} -O2 -fPIC -w ${CFLAGS:-} -Ivm/include -c -o "$ctmp/$f.o" lib/ipl/cfuncs/$f.c 2>"$ctmp/$f.err"; then
		echo "build.sh: lib/ipl/cfuncs/$f.c does not compile here: left out of lib/libcfunc.so" >&2
		sed 's/^/  /' "$ctmp/$f.err" | head -5 >&2
	fi
done
case "$(uname -s)" in
Darwin*) ${CC:-cc} -bundle -undefined dynamic_lookup -o lib/libcfunc.so.new "$ctmp"/*.o ;;
*) ${CC:-cc} -shared -fPIC -o lib/libcfunc.so.new "$ctmp"/*.o $netlibs ;;
esac
rm -rf "$ctmp"
mv lib/libcfunc.so.new lib/libcfunc.so
echo "built lib/libcfunc.so"

# The programs Arizona's ipl/BuildBin builds into its bin: built by icon95
# from lib/ipl into the root's bin.
top=$(pwd)
for p in colrbook colrpick fontpick palette wevents xgamma; do
	ICON95ROOT=$top bin/icon95 build -o bin/$p lib/ipl/gprogs/$p.icn
done
(cd lib/ipl/gpacks/vib && ICON95ROOT=$top "$top/bin/icon95" build -o "$top/bin/vib" vib.icn)
echo "built bin/colrbook bin/colrpick bin/fontpick bin/palette bin/wevents bin/xgamma bin/vib"
