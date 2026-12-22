#!/usr/bin/env bash
set -e

# ==============================================================================
# Fetch Conformance Test Fixtures into .cache/fixtures
# Supports TypeScript (v6.0.3), TC39 (test262), and Babel fixtures
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CACHE_DIR="${CACHE_DIR:-$ROOT_DIR/.cache/fixtures}"

SUITE="all"
FORCE=false

for arg in "$@"; do
    case "$arg" in
        --force|-f)
            FORCE=true
            ;;
        --clean)
            echo "🧹 Cleaning cache directory: $CACHE_DIR"
            rm -rf "$CACHE_DIR"
            exit 0
            ;;
        ts|typescript)
            SUITE="ts"
            ;;
        test262|tc39)
            SUITE="test262"
            ;;
        babel)
            SUITE="babel"
            ;;
        all)
            SUITE="all"
            ;;
    esac
done

mkdir -p "$CACHE_DIR"

fetch_typescript() {
    local target_dir="$CACHE_DIR/typescript"
    if [ "$FORCE" = false ] && [ -d "$target_dir/tests/cases" ]; then
        local count=$(find "$target_dir/tests/cases" -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" \) 2>/dev/null | wc -l)
        if [ "$count" -gt 1000 ]; then
            echo "⚡ TypeScript fixtures already cached in $target_dir ($count test files found). Use --force to re-fetch."
            return 0
        fi
    fi

    echo "📥 Downloading TypeScript v6.0.3 test fixtures (Sparse Checkout)..."
    rm -rf "$target_dir"
    mkdir -p "$target_dir"

    git clone \
        --depth 1 \
        --filter=blob:none \
        --no-checkout \
        --branch v6.0.3 \
        https://github.com/microsoft/TypeScript.git \
        "$target_dir"

    cd "$target_dir"
    git sparse-checkout set --no-cone "tests/cases/**" "tests/baselines/reference/**"
    git checkout -f v6.0.3
    cd "$ROOT_DIR"

    local total=$(find "$target_dir/tests/cases" -type f \( -name "*.ts" -o -name "*.tsx" \) | wc -l)
    echo "✅ TypeScript fixtures downloaded successfully ($total test files)."
}

fetch_test262() {
    local target_dir="$CACHE_DIR/test262"
    if [ "$FORCE" = false ] && [ -d "$target_dir/test/language" ]; then
        local count=$(find "$target_dir/test/language" -type f -name "*.js" 2>/dev/null | wc -l)
        if [ "$count" -gt 1000 ]; then
            echo "⚡ TC39 test262 fixtures already cached in $target_dir ($count test files found). Use --force to re-fetch."
            return 0
        fi
    fi

    echo "📥 Downloading TC39 test262 fixtures (Sparse Checkout)..."
    rm -rf "$target_dir"
    mkdir -p "$target_dir"

    git clone \
        --depth 1 \
        --filter=blob:none \
        --no-checkout \
        --branch main \
        https://github.com/tc39/test262.git \
        "$target_dir"

    cd "$target_dir"
    git sparse-checkout set --no-cone "test/language/**" "harness/**"
    git checkout -f main
    cd "$ROOT_DIR"

    local total=$(find "$target_dir/test/language" -type f -name "*.js" | wc -l)
    echo "✅ TC39 test262 fixtures downloaded successfully ($total test files)."
}

fetch_babel() {
    local target_dir="$CACHE_DIR/babel"
    if [ "$FORCE" = false ] && [ -d "$target_dir/packages/babel-parser/test/fixtures" ]; then
        local count=$(find "$target_dir/packages/babel-parser/test/fixtures" -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" \) 2>/dev/null | wc -l)
        if [ "$count" -gt 500 ]; then
            echo "⚡ Babel fixtures already cached in $target_dir ($count test files found). Use --force to re-fetch."
            return 0
        fi
    fi

    echo "📥 Downloading Babel parser fixtures (Sparse Checkout)..."
    rm -rf "$target_dir"
    mkdir -p "$target_dir"

    git clone \
        --depth 1 \
        --filter=blob:none \
        --no-checkout \
        --branch main \
        https://github.com/babel/babel.git \
        "$target_dir"

    cd "$target_dir"
    git sparse-checkout set --no-cone "packages/babel-parser/test/fixtures/**"
    git checkout -f main
    cd "$ROOT_DIR"

    local total=$(find "$target_dir/packages/babel-parser/test/fixtures" -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" \) | wc -l)
    echo "✅ Babel fixtures downloaded successfully ($total test files)."
}

case "$SUITE" in
    ts)
        fetch_typescript
        ;;
    test262)
        fetch_test262
        ;;
    babel)
        fetch_babel
        ;;
    all)
        fetch_typescript
        fetch_test262
        fetch_babel
        ;;
    *)
        echo "❌ Unknown suite: $SUITE (options: ts, test262, babel, all)"
        exit 1
        ;;
esac

echo ""
echo "🎉 Conformance fixtures setup completed in $CACHE_DIR"
