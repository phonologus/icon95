#!/bin/sh
# Install icon95-vm into a icon95 root, where icon95 run finds it:
# ROOT/libexec/icon95-vm. ROOT defaults to $ICON95ROOT, else this checkout
# (a checkout of icon95 is a root; ../build.sh installs it there too).
# Builds first if needed.
#
#   tools/install.sh [root]
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
root=${1:-${ICON95ROOT:-$here/..}}
root=$(cd "$root" && pwd)
[ -d "$root/lib/ipl/procs" ] || { echo "install.sh: $root is not a icon95 root" >&2; exit 2; }
[ -x "$here/bin/icon95-vm" ] || "$here/build.sh"
mkdir -p "$root/libexec"
cp "$here/bin/icon95-vm" "$root/libexec/icon95-vm.new"
mv "$root/libexec/icon95-vm.new" "$root/libexec/icon95-vm"
echo "$root/libexec/icon95-vm"
