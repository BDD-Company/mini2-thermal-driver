#!/bin/bash
# Get the Raspberry Pi libcamera source that libcamera-rs300.patch is made for
# and apply the patch.
# Usage: libcamera-checkout.sh [dir]   (default dir: ./libcamera)
# The base is the source of the Pi OS package libcamera0.5 0.5.2+rpt20250903.
set -euo pipefail

TAG=v0.5.2+rpt20250903
SHA=bfd68f786964636b09f8122e6c09c230367390e7
REPO=https://github.com/raspberrypi/libcamera.git
PATCH=$(dirname "$(readlink -f "$0")")/libcamera-rs300.patch
DIR=${1:-libcamera}

if [ -d "$DIR/.git" ]; then
	git -C "$DIR" fetch -q --depth 1 origin tag "$TAG"
else
	git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" "$REPO" "$DIR"
fi
git -C "$DIR" checkout -q -f "$SHA"
git -C "$DIR" clean -q -fd

[ "$(git -C "$DIR" rev-parse HEAD)" = "$SHA" ] || {
	echo "error: $TAG does not point to $SHA" >&2; exit 1; }

git -C "$DIR" apply --index "$PATCH"
echo "$DIR: $TAG ($SHA) with $(basename "$PATCH") applied"
git -C "$DIR" status --short
