#!/bin/sh
# Verifies that the patch applies to a clean VLC 3.0.x checkout.
set -eu

VERSION=${VLC_VERSION:-3.0.20}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

git clone --depth 1 --branch "$VERSION" -q https://github.com/videolan/vlc.git "$TMP/vlc"
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$TMP/vlc"
git apply --check "$ROOT/patches/0001-qt-jumpskip-timeline.patch"
echo "patch applies to VLC $VERSION"
