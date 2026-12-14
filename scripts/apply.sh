#!/bin/sh
# Applies the JumpSkip Qt patch to a VLC source tree.
set -eu

VLC_DIR=${1:-}
if [ -z "$VLC_DIR" ] || [ ! -d "$VLC_DIR" ]; then
    echo "usage: $0 /path/to/vlc-source" >&2
    exit 1
fi

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
PATCH="$ROOT/patches/0001-qt-jumpskip-timeline.patch"

cd "$VLC_DIR"
git apply --check "$PATCH"
git apply "$PATCH"
echo "applied $(basename "$PATCH") to $VLC_DIR"
