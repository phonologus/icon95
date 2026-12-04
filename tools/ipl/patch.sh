#!/bin/sh
# icon95's changes to the Icon Program Library in lib/ipl, applied by
# tools/ipl/update.sh after it copies a fresh IPL (and safe to run again:
# a file already changed is left alone). Each change replaces a line of
# upstream's that must occur exactly once; if upstream has changed so
# that it does not, the script stops and says so, for the change to be
# looked at again. The changed files are listed in lib/ipl/UPSTREAM.
#
#   tools/ipl/patch.sh
#
# The changes are icon-sdl's (github.com/phonologus/icon-sdl, branch
# sdl-graphics), with icon95's names: icon95 predefines _ICON95_GRAPHICS,
# not _X_WINDOW_SYSTEM, and its keys are X
# keysyms, so the key names are defined under _X_KEYSYMS, which either
# symbol defines:
#
#   gincl/keysyms.icn  defines _X_KEYSYMS and names the keys under it
#   gprocs/vtext.icn   tests _X_KEYSYMS for the keypad keys
#
# And vib builds its prototypes with icon95 build, not icont, which an
# icon95 installation lacks:
#
#   gpacks/vib/vibdefn.icn  BUILDPROTO runs icon95 build
set -eu
here=$(cd "$(dirname "$0")" && pwd)
ipl=$(cd "$here/../../lib/ipl" && pwd)
changed=""

# change FILE OLD NEW REASON: replace the line OLD of FILE (exactly once)
# with the lines of file NEW.
change() {
	f=$ipl/$1
	if grep -q "^# icon95: " "$f"; then
		echo "patch.sh: $1: already changed"
		return
	fi
	n=$(grep -cxF -- "$2" "$f" || true)
	if [ "$n" != 1 ]; then
		echo "patch.sh: $1: expected the line '$2' once, found it $n times:" >&2
		echo "patch.sh: upstream has changed; look at this change again" >&2
		exit 1
	fi
	awk -v old="$2" -v new="$3" '
		$0 == old { while ((getline l < new) > 0) print l; next }
		{ print }' "$f" >"$f.new"
	mv "$f.new" "$f"
	changed="$changed $1"
	echo "patch.sh: $1: $4"
}

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

cat >"$tmp" <<'EOF'
# icon95: _X_KEYSYMS: keys are reported as X keysyms. That is so under X,
# and also under icon95, whose display servers all
# report keys exactly as X does. (tools/ipl/patch.sh)
$ifdef _X_WINDOW_SYSTEM
$define _X_KEYSYMS
$endif
$ifdef _ICON95_GRAPHICS
$define _X_KEYSYMS
$endif

$ifdef _X_KEYSYMS
EOF
change gincl/keysyms.icn '$ifdef _X_WINDOW_SYSTEM' "$tmp" \
	"key names under _X_KEYSYMS (X or icon95)"

cat >"$tmp" <<'EOF'
# icon95: the keypad keys are X keysyms under _X_KEYSYMS (tools/ipl/patch.sh)
$ifndef _X_KEYSYMS
EOF
change gprocs/vtext.icn '$ifndef _X_WINDOW_SYSTEM' "$tmp" \
	"keypad keys under _X_KEYSYMS"

cat >"$tmp" <<'EOF'
# icon95: prototypes are built by icon95 build (tools/ipl/patch.sh)
      $define BUILDPROTO ("icon95 build -o " || PROTOEXE || " " || PROTOFILE)
EOF
change gpacks/vib/vibdefn.icn '      $define BUILDPROTO ("icont -s -o" || PROTOEXE || " " || PROTOFILE)' "$tmp" \
	"vib's prototypes built by icon95 build"

# Record the changed files in UPSTREAM (below the upstream hashes).
up=$ipl/UPSTREAM
for f in $changed; do
	grep -qx "patched $f" "$up" || echo "patched $f" >>"$up"
done
