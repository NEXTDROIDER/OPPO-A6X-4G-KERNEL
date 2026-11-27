#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_DIR="${KERNEL_DIR:-$ROOT/kernel}"
OUT_DIR="${OUT_DIR:-$ROOT/out}"
DEFCONFIG="${DEFCONFIG:-tango32_defconfig}"
JOBS="${JOBS:-$(nproc)}"

if [[ ! -f "$ROOT/device/target.json" ]]; then
  echo "ERROR: missing device/target.json" >&2
  exit 1
fi
if [[ ! -f "$KERNEL_DIR/Makefile" ]]; then
  echo "ERROR: kernel source is missing. This repository is currently a scaffold." >&2
  exit 1
fi
if [[ ! -f "$KERNEL_DIR/arch/arm64/configs/$DEFCONFIG" ]]; then
  echo "ERROR: $DEFCONFIG is not present. Do not substitute another device's defconfig." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
make -C "$KERNEL_DIR" O="$OUT_DIR" ARCH=arm64 LLVM=1 "$DEFCONFIG"
make -C "$KERNEL_DIR" O="$OUT_DIR" ARCH=arm64 LLVM=1 -j"$JOBS" Image modules
make -C "$KERNEL_DIR" O="$OUT_DIR" ARCH=arm64 LLVM=1 kernelrelease
