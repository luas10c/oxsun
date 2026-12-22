#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Cross-compile the NAPI addon into every packages/transform-* platform dir.
# Output: packages/<triple>/<triple>.node
#
# Usage:
#   ./build_platforms.sh [all|linux|darwin|windows|<triple>] [--force|-f] [--clean]
#
# Prerequisite (headers + Windows import libs):
#   ./fetch_node_libs.sh
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR"
HEADERS="$ROOT_DIR/.cache/node/headers/include/node"
LIBS="$ROOT_DIR/.cache/node/libs"

FILTER="all"
FORCE=false

for arg in "$@"; do
    case "$arg" in
        --force|-f)
            FORCE=true
            ;;
        --clean)
            echo "🧹 Removing built platform binaries..."
            rm -f "$ROOT_DIR"/packages/transform-*/transform-*.node
            exit 0
            ;;
        all|linux|darwin|windows|transform-*)
            FILTER="$arg"
            ;;
        *)
            echo "❌ Unknown argument: $arg"
            echo "   Usage: $0 [all|linux|darwin|windows|<triple>] [--force|-f] [--clean]"
            exit 1
            ;;
    esac
done

if [ ! -f "$HEADERS/node_api.h" ]; then
    echo "❌ Node headers not found in $HEADERS"
    echo "   Run ./fetch_node_libs.sh first."
    exit 1
fi

SPLAT="$ROOT_DIR/.cache/msvc-splat"
needs_windows() {
    case "$FILTER" in
        all|windows|transform-win32-*) return 0 ;;
        *) return 1 ;;
    esac
}

# Fail fast when the xwin splat is incomplete (missing dirs produce cryptic
# lld/cimport errors). Re-splat offline from .cache/xwin-cache when possible.
ensure_msvc_splat() {
    needs_windows || return 0
    local missing=0
    for d in crt/include sdk/include/shared sdk/include/um sdk/include/ucrt; do
        [ -d "$SPLAT/$d" ] || { echo "❌ missing $SPLAT/$d"; missing=1; }
    done
    for a in x86_64 aarch64 x86; do
        for d in "crt/lib/$a" "sdk/lib/um/$a" "sdk/lib/ucrt/$a"; do
            [ -d "$SPLAT/$d" ] || { echo "❌ missing $SPLAT/$d"; missing=1; }
        done
    done
    [ "$missing" = 0 ] && return 0
    echo "❌ Incomplete MSVC SDK in $SPLAT."
    echo "   Re-create it with:"
    echo "     cargo install xwin && xwin --accept-license --arch x86_64 --arch aarch64 --arch x86 \\"
    echo "       --cache-dir .cache/xwin-cache splat --output $SPLAT"
    exit 1
}

# MSVC-only integer suffixes (0x...ui{8,16,32,64}, ...i{8,16,32,64} in
# stdint.h/limits.h) are rejected by Zig's C translator. Generate an overlay
# that shadows those two headers with standard-suffix (ull/ll) equivalents.
FIXED="$ROOT_DIR/.cache/msvc-fixed/include"
ensure_msvc_overlay() {
    if [ -f "$FIXED/stdint.h" ] && [ -f "$FIXED/limits.h" ] && [ "$FORCE" = false ]; then
        return 0
    fi
    echo "🔧 Generating MSVC header overlay in $FIXED..."
    mkdir -p "$FIXED"
    for h in stdint.h limits.h; do
        python3 - "$SPLAT/crt/include/$h" "$FIXED/$h" <<'EOF'
import re, sys
src = open(sys.argv[1]).read()
src = re.sub(r'0[xX][0-9a-fA-F]+ui(?:8|16|32|64)', lambda m: re.sub(r'ui(?:8|16|32|64)$', 'ull', m.group(0)), src)
src = re.sub(r'(?<=[0-9])i(?:8|16|32|64)(?![0-9a-zA-Z_])', 'll', src)
open(sys.argv[2], 'w').write(src)
EOF
    done
    if grep -rE '0[xX][0-9a-fA-F]+ui(8|16|32|64)|[^0-9a-zA-Z_0-9][0-9]+i(8|16|32|64)' "$FIXED" ; then
        echo "❌ overlay still contains MSVC suffixes"
        exit 1
    fi
    echo "✅ MSVC header overlay ready."
}

ensure_msvc_splat
case "$FILTER" in
    windows|all|transform-win32-*)
        ensure_msvc_overlay
        ;;
esac

# triple | zig target | windows node.lib dir (empty when N/A)
MATRIX="
transform-linux-x64-gnu|x86_64-linux-gnu|
transform-linux-x64-musl|x86_64-linux-musl|
transform-linux-arm64-gnu|aarch64-linux-gnu|
transform-linux-arm64-musl|aarch64-linux-musl|
transform-linux-arm-gnueabihf|arm-linux-gnueabihf|
transform-linux-ppc64-gnu|powerpc64le-linux-gnu|
transform-linux-s390x-gnu|s390x-linux-gnu|
transform-darwin-x64|x86_64-macos|
transform-darwin-arm64|aarch64-macos|
transform-win32-x64-msvc|x86_64-windows-msvc|$LIBS/win-x64
transform-win32-arm64-msvc|aarch64-windows-msvc|$LIBS/win-arm64
transform-win32-ia32-msvc|x86-windows-msvc|$LIBS/win-x86
"

match_filter() {
    case "$FILTER" in
        all) return 0 ;;
        linux) [[ "$1" == transform-linux-* ]] && return 0 || return 1 ;;
        darwin) [[ "$1" == transform-darwin-* ]] && return 0 || return 1 ;;
        windows) [[ "$1" == transform-win32-* ]] && return 0 || return 1 ;;
        *) [[ "$1" == "$FILTER" ]] && return 0 || return 1 ;;
    esac
}

built=0
skipped=0
failed=0

while IFS='|' read -r triple ztarget libdir; do
    [ -z "$triple" ] && continue
    match_filter "$triple" || continue

    pkgdir="$ROOT_DIR/packages/$triple"
    out="$pkgdir/$triple.node"
    if [ "$FORCE" = false ] && [ -s "$out" ]; then
        echo "⚡ $triple already built. Use --force to rebuild."
        skipped=$((skipped + 1))
        continue
    fi

    if [ -n "$libdir" ] && [ ! -f "$libdir/node.lib" ]; then
        echo "❌ $triple needs $libdir/node.lib — run ./fetch_node_libs.sh libs first."
        failed=$((failed + 1))
        continue
    fi

    echo "🔨 $triple ($ztarget)..."
    args=(--release=small "-Dtarget=$ztarget" "-Dnode_include=$HEADERS" --prefix "$pkgdir")
    if [ -n "$libdir" ]; then
        args+=("-Dnode_lib=$libdir")
    fi
    if (cd "$ROOT_DIR" && zig build "${args[@]}"); then
        if [ -f "$pkgdir/transform.node" ]; then
            mv -f "$pkgdir/transform.node" "$out"
        fi
        if [ -s "$out" ]; then
            echo "✅ $triple -> $out"
            built=$((built + 1))
        else
            echo "❌ $triple: output missing after build."
            failed=$((failed + 1))
        fi
    else
        echo "❌ $triple: zig build failed."
        failed=$((failed + 1))
    fi
done <<< "$MATRIX"

echo ""
echo "🎉 Platforms done: $built built, $skipped skipped, $failed failed."
[ "$failed" -gt 0 ] && exit 1
exit 0
