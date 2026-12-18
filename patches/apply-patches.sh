#!/usr/bin/env bash
# Terapkan patch haptics frameworks/base untuk ROM berbasis AOSPA (PredatorOS / PenguinOS).
# Jalankan dari root source ROM:
#   bash vendor/qcom/opensource/vibrator/patches/apply-patches.sh [--check] [--slider-only|--disable-slider|--all]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FW_DIR="${1:-}"
CHECK=0
MODE="default"

# Parse flags
ARGS=()
for arg in "$@"; do
    case "$arg" in
        --check) CHECK=1 ;;
        --slider-only) MODE="slider-only" ;;
        --disable-slider) MODE="disable-slider" ;;
        --all) MODE="all" ;;
        -h|--help)
            echo "Usage: bash $0 [--check] [--slider-only|--disable-slider|--all] [rom_root]"
            echo "  (default)         : 0005 (scroll/edge 1x) + 0006 (slider halus) + 0007 (tombol volume 1x)"
            echo "  --slider-only     : 0006 saja"
            echo "  --disable-slider  : 0005 + 0007 + 0008 (scroll 1x, tombol volume 1x, slider mati bawaan)"
            echo "  --all             : 0005 + 0006 + 0007 + 0008"
            echo "  --check           : dry-run saja (git apply --check)"
            exit 0
            ;;
        *) ARGS+=("$arg") ;;
    esac
done

ROM_ROOT="${ARGS[0]:-$(pwd)}"
TARGET="$ROM_ROOT/frameworks/base"
PATCH_DIR="$SCRIPT_DIR/frameworks_base"

if [ ! -d "$TARGET/.git" ] && [ ! -f "$TARGET/.git" ]; then
    echo "Error: frameworks/base tidak ditemukan di $ROM_ROOT" >&2
    exit 1
fi

case "$MODE" in
    slider-only)
        PATCHES=(
            "0006-SystemUI-volume-slider-haptics-smoother.patch"
        )
        ;;
    disable-slider)
        PATCHES=(
            "0005-EdgeEffect-scroll-haptic-once.patch"
            "0007-volume-key-haptic-once.patch"
            "0008-SystemUI-disable-volume-slider-haptics.patch"
        )
        ;;
    all)
        PATCHES=(
            "0005-EdgeEffect-scroll-haptic-once.patch"
            "0006-SystemUI-volume-slider-haptics-smoother.patch"
            "0007-volume-key-haptic-once.patch"
            "0008-SystemUI-disable-volume-slider-haptics.patch"
        )
        ;;
    *)
        PATCHES=(
            "0005-EdgeEffect-scroll-haptic-once.patch"
            "0006-SystemUI-volume-slider-haptics-smoother.patch"
            "0007-volume-key-haptic-once.patch"
        )
        ;;
esac

for p in "${PATCHES[@]}"; do
    FILE="$PATCH_DIR/$p"
    if git -C "$TARGET" apply --reverse --check "$FILE" 2>/dev/null; then
        echo "[SKIP] $p (sudah diterapkan)"
        continue
    fi
    if [ "$CHECK" -eq 1 ]; then
        git -C "$TARGET" apply --check "$FILE"
        echo "[OK]   $p (bisa diterapkan)"
    else
        git -C "$TARGET" apply "$FILE"
        echo "[DONE] $p"
    fi
done
