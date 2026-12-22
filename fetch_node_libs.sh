#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Fetch Node.js 24 headers + Windows `node.lib` import libraries needed to
# compile the N-API addon (see build_platforms.sh and build.zig).
#
# Outputs (under $ROOT_DIR/.cache):
#   node/headers/include/node/node_api.h            (+ js_native_api.h, node.h, uv, v8, ...)
#   node/libs/win-x64/node.lib
#   node/libs/win-arm64/node.lib
#   node/libs/win-x86/node.lib                       (see WIN_X86_NODE_VERSION note below)
#
# Usage:
#   ./fetch_node_libs.sh [all|headers|libs] [--force|-f]
#
# Environment:
#   NODE_VERSION=24.11.0        Node.js version; MUST be Node.js 24 (x.y.z). Leading "v" ok.
#   WIN_X86_NODE_VERSION=v22.22.3
#                              Node version to fetch win-x86/node.lib from when Node 24
#                              does not ship it. Node-API is ABI-stable, so an older
#                              node.lib is safe for linking; headers still come from NODE_VERSION.
#   FORCE=1                    Re-download even if files already exist.
#
# Prerequisites: bash, curl (or wget), tar.
# Prerequisite (called by build_platforms.sh): ./fetch_node_libs.sh
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR"

# ---- Node.js 24 -------------------------------------------------------------

NODE_VERSION="${NODE_VERSION:-24.11.0}"
NODE_VERSION="${NODE_VERSION#v}"          # strip leading "v"

# Node.js 24 is required.
case "$NODE_VERSION" in
    24|24.*) ;;
    *)
        echo "❌ Node.js 24 is required (NODE_VERSION must be 24.x), got: $NODE_VERSION" >&2
        exit 1
        ;;
esac

# Normalize bare "24" to a concrete pinned release.
if [ "$NODE_VERSION" = "24" ]; then
    NODE_VERSION="24.11.0"
fi

V="v$NODE_VERSION"
BASE="https://nodejs.org/dist/$V"

# Node 24 dropped 32-bit Windows; win-x86 node.lib still ships on Node 22/20.
# Node-API is ABI-stable, so linking win32-ia32 against this lib is safe.
WIN_X86_NODE_VERSION="${WIN_X86_NODE_VERSION:-v22.22.3}"
if [[ "$WIN_X86_NODE_VERSION" != v* ]]; then
    WIN_X86_NODE_VERSION="v$WIN_X86_NODE_VERSION"
fi

# ---- Paths (must match build_platforms.sh / build.zig) ----------------------

CACHE_DIR="$ROOT_DIR/.cache"
HEADERS_ROOT="$CACHE_DIR/node/headers"            # -> $HEADERS_ROOT/include/node/node_api.h
LIBS_DIR="$CACHE_DIR/node/libs"                   # -> $LIBS_DIR/win-{x64,arm64,x86}/node.lib

FORCE="${FORCE:-0}"

# ---- Args -------------------------------------------------------------------

MODE="all"
for arg in "$@"; do
    case "$arg" in
        --force|-f) FORCE=1 ;;
        all|headers|libs) MODE="$arg" ;;
        *) echo "❌ Unknown argument: $arg"; echo "   Usage: $0 [all|headers|libs] [--force|-f]"; exit 1 ;;
    esac
done

# ---- Helpers ----------------------------------------------------------------

if command -v curl >/dev/null 2>&1; then
    DL_TOOL="curl"
elif command -v wget >/dev/null 2>&1; then
    DL_TOOL="wget"
else
    echo "❌ need curl or wget" >&2
    exit 1
fi

if ! command -v tar >/dev/null 2>&1; then
    echo "❌ need tar" >&2
    exit 1
fi

TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

# download <url> <dest>  -> 0 on success, 1 on failure (does not abort under `set -e` when used in `if`)
download() {
    local url="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    local tmp_dest="$dest.part"
    rm -f "$tmp_dest"
    local ok=1
    if [ "$DL_TOOL" = "curl" ]; then
        if curl -fL --retry 3 --retry-delay 1 --connect-timeout 15 -o "$tmp_dest" "$url"; then ok=0; fi
    else
        if wget -q -O "$tmp_dest" "$url"; then ok=0; fi
    fi
    if [ "$ok" -eq 0 ] && [ -s "$tmp_dest" ]; then
        mv -f "$tmp_dest" "$dest"
        return 0
    fi
    rm -f "$tmp_dest"
    return 1
}

# ---- Node.js 24 headers -----------------------------------------------------

fetch_headers() {
    local dest_check="$HEADERS_ROOT/include/node/node_api.h"
    if [ "$FORCE" != "1" ] && [ -f "$dest_check" ]; then
        echo "✅ Node headers already present at $HEADERS_ROOT/include/node (use --force to re-download)."
        return 0
    fi

    echo "⬇️  Node.js $V headers..."
    local tarball="$TMP/node-$V-headers.tar.gz"
    if ! download "$BASE/node-$V-headers.tar.gz" "$tarball"; then
        echo "❌ failed to download $BASE/node-$V-headers.tar.gz" >&2
        exit 1
    fi

    rm -rf "$TMP/node-$V"
    tar -xzf "$tarball" -C "$TMP"

    local src="$TMP/node-$V/include"
    if [ ! -f "$src/node/node_api.h" ]; then
        echo "❌ headers tarball did not contain include/node/node_api.h" >&2
        exit 1
    fi

    mkdir -p "$HEADERS_ROOT/include"
    # Copy include/* into .cache/node/headers/include (gives include/node/node_api.h)
    cp -R "$src/." "$HEADERS_ROOT/include/"

    echo "✅ Node headers -> $HEADERS_ROOT/include/node"
}

# ---- Windows node.lib (for build_platforms.sh win32 targets + build.zig) -----

fetch_win_lib() {
    local arch="$1"      # win-x64 | win-arm64
    local url="$BASE/$arch/node.lib"
    local dest="$LIBS_DIR/$arch/node.lib"

    if [ "$FORCE" != "1" ] && [ -f "$dest" ]; then
        echo "✅ $arch/node.lib already present."
        return 0
    fi

    echo "⬇️  Node.js $V $arch/node.lib..."
    if ! download "$url" "$dest"; then
        echo "❌ failed to download $url" >&2
        exit 1
    fi
    echo "✅ $arch/node.lib -> $dest"
}

fetch_win_x86() {
    local dest="$LIBS_DIR/win-x86/node.lib"

    if [ "$FORCE" != "1" ] && [ -f "$dest" ]; then
        echo "✅ win-x86/node.lib already present."
        return 0
    fi

    echo "⬇️  Node.js $V win-x86/node.lib..."
    if download "$BASE/win-x86/node.lib" "$dest"; then
        echo "✅ win-x86/node.lib -> $dest"
        return 0
    fi

    # Node.js 24 no longer ships 32-bit Windows artifacts. Fall back to a Node
    # release that still ships win-x86/node.lib. Node-API is ABI-stable, so the
    # lib version does not need to match NODE_VERSION (headers still do).
    echo "⚠️  Node.js $V has no win-x86/node.lib; falling back to $WIN_X86_NODE_VERSION (Node-API is ABI-stable)." >&2
    local fallback="https://nodejs.org/dist/$WIN_X86_NODE_VERSION/win-x86/node.lib"
    if ! download "$fallback" "$dest"; then
        echo "❌ failed to download win-x86/node.lib from $BASE and $fallback" >&2
        exit 1
    fi
    echo "✅ win-x86/node.lib -> $dest (from $WIN_X86_NODE_VERSION)"
}

fetch_libs() {
    mkdir -p "$LIBS_DIR/win-x64" "$LIBS_DIR/win-arm64" "$LIBS_DIR/win-x86"
    fetch_win_lib win-x64
    fetch_win_lib win-arm64
    fetch_win_x86
}

# ---- Run --------------------------------------------------------------------

echo "Node.js 24 target: $V"
echo "Cache: $CACHE_DIR"

case "$MODE" in
    all)     fetch_headers; fetch_libs ;;
    headers) fetch_headers ;;
    libs)    fetch_libs ;;
esac

echo ""
echo "🎉 Done. build_platforms.sh can now run."
