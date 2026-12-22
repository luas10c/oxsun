#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR"

SPLAT="$ROOT_DIR/.cache/msvc-splat"
XWIN_CACHE="$ROOT_DIR/.cache/xwin-cache"
BIN_DIR="$ROOT_DIR/.cache/bin"

# Pin a version for reproducible builds.
XWIN_VERSION="0.6.5"

# Pin the Windows SDK version. xwin 0.6.5 otherwise picks the newest SDK in
# the manifest (e.g. Win11SDK_10.0.26100) and fails with
# "unable to find x86_64 headers for Win11SDK_...". 10.0.22621 (Win11) splats
# cleanly for x86_64/aarch64/x86. Override with SDK_VERSION if needed.
SDK_VERSION="${SDK_VERSION:-10.0.22621}"

XWIN_ARCHIVE="xwin-${XWIN_VERSION}-x86_64-unknown-linux-musl.tar.gz"
XWIN_URL="https://github.com/Jake-Shadle/xwin/releases/download/${XWIN_VERSION}/${XWIN_ARCHIVE}"

XWIN="$BIN_DIR/xwin"

mkdir -p "$BIN_DIR"
mkdir -p "$XWIN_CACHE"

# ------------------------------------------------------------------------------

if [ ! -x "$XWIN" ]; then
    echo "⬇️  Downloading xwin ${XWIN_VERSION}..."

    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT

    curl --fail --location --silent --show-error \
        "$XWIN_URL" \
        -o "$TMP/xwin.tar.gz"

    tar -xzf "$TMP/xwin.tar.gz" -C "$TMP"

    install \
        "$TMP/xwin-${XWIN_VERSION}-x86_64-unknown-linux-musl/xwin" \
        "$XWIN"

    echo "✅ xwin installed at $XWIN"
fi

# ------------------------------------------------------------------------------

if [ -d "$SPLAT/crt/include" ] &&
   [ -d "$SPLAT/sdk/include/shared" ] &&
   [ -d "$SPLAT/sdk/include/um" ] &&
   [ -d "$SPLAT/sdk/include/ucrt" ] &&
   [ -d "$SPLAT/crt/lib/x86_64" ] &&
   [ -d "$SPLAT/sdk/lib/um/x86_64" ] &&
   [ -d "$SPLAT/sdk/lib/ucrt/x86_64" ] &&
   [ -d "$SPLAT/crt/lib/aarch64" ] &&
   [ -d "$SPLAT/sdk/lib/um/aarch64" ] &&
   [ -d "$SPLAT/sdk/lib/ucrt/aarch64" ] &&
   [ -d "$SPLAT/crt/lib/x86" ] &&
   [ -d "$SPLAT/sdk/lib/um/x86" ] &&
   [ -d "$SPLAT/sdk/lib/ucrt/x86" ]; then

    echo "✅ MSVC SDK already exists at $SPLAT"
    exit 0
fi

echo "⬇️  Downloading MSVC CRT + Windows SDK..."
echo "   architectures: x86_64, aarch64, x86"

rm -rf "$SPLAT"
mkdir -p "$SPLAT"

"$XWIN" \
    --accept-license \
    --arch x86_64 \
    --arch aarch64 \
    --arch x86 \
    --sdk-version "$SDK_VERSION" \
    --cache-dir "$XWIN_CACHE" \
    splat \
    --output "$SPLAT"

echo ""
echo "✅ MSVC SDK ready:"
echo "   $SPLAT"
