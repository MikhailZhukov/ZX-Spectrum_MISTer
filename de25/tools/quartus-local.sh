#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs Quartus Prime Pro 26.3 from a local install instead of the Docker container:
#   QUARTUS_RUN=$PWD/de25/tools/quartus-local.sh sh de25/tools/build.sh
# QUARTUS_HOME defaults to ~/.local/apps/altera_pro/26.3 (Altera Pro's default user install).
# Mirrors quartus-image.sh's PATH: ip-deploy lives in qsys/bin, not quartus/bin.
set -eu
[ $# -ge 1 ] || { echo "usage: ${0##*/} COMMAND [ARGS...]" >&2; exit 2; }
QHOME=${QUARTUS_HOME:-$HOME/.local/apps/altera_pro/26.3}
[ -x "$QHOME/quartus/bin/quartus_sh" ] || { echo "${0##*/}: no quartus_sh under $QHOME/quartus/bin (set QUARTUS_HOME)" >&2; exit 1; }
[ -x "$QHOME/qsys/bin/ip-deploy" ] || { echo "${0##*/}: no ip-deploy under $QHOME/qsys/bin" >&2; exit 1; }
QUARTUS_ROOTDIR="$QHOME/quartus"
PATH="$QHOME/quartus/bin:$QHOME/qsys/bin:$QHOME/syscon/bin:$QHOME/niosv/bin:$PATH"
LANG=en_US.utf8
export QUARTUS_ROOTDIR PATH LANG
# Quartus 26.3's FlexLM host-ID probe aborts inside the container's libudev (quartus_fit SIGABRT in realloc);
# preload the same no-udev stub the Docker runner mounts over libudev.so.1.
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
stub="$here/../../.quartus-run/libudev.so.1"
if [ ! -f "$stub" ] || [ "$here/udev-stub.c" -nt "$stub" ]; then
	mkdir -p "${stub%/*}"
	${CC:-cc} -shared -fPIC -O2 -Wl,-soname,libudev.so.1 -o "$stub" "$here/udev-stub.c"
fi
LD_PRELOAD="$stub${LD_PRELOAD:+:$LD_PRELOAD}"
LD_LIBRARY_PATH="${stub%/*}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_PRELOAD LD_LIBRARY_PATH
exec "$@"
