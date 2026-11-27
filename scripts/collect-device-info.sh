#!/system/bin/sh
# Collect non-secret CPH2819 kernel/device identity data.
# Run in Termux: sh scripts/collect-device-info.sh
set -eu

OUT="${1:-cph2819-device-report.txt}"
TMP="${OUT}.tmp"
umask 077

{
  echo "=== DEVICE IDENTITY ==="
  for key in \
    ro.product.manufacturer ro.product.brand ro.product.model \
    ro.product.device ro.product.name ro.product.board \
    ro.board.platform ro.boot.hardware ro.boot.product.hardware.sku \
    ro.build.version.release ro.build.version.sdk \
    ro.build.version.security_patch ro.build.display.id \
    ro.build.fingerprint ro.vendor.build.fingerprint \
    ro.bootimage.build.fingerprint ro.bootloader; do
    printf '%s=' "$key"
    getprop "$key" 2>/dev/null || true
  done

  echo
  echo "=== KERNEL ==="
  uname -a
  printf 'kernel_release='
  uname -r
  echo "--- /proc/version ---"
  cat /proc/version 2>/dev/null || true
  echo "--- /proc/cmdline ---"
  cat /proc/cmdline 2>/dev/null || true
  echo "--- /proc/bootconfig ---"
  cat /proc/bootconfig 2>/dev/null || true

  echo
  echo "=== DEVICE TREE MODEL / COMPATIBLE ==="
  for f in /proc/device-tree/model /proc/device-tree/compatible; do
    if [ -r "$f" ]; then
      printf '%s: ' "$f"
      tr '\000' ',' < "$f"
      echo
    fi
  done

  echo
  echo "=== BOOT-RELATED PARTITIONS (SYMLINKS ONLY) ==="
  for d in /dev/block/by-name /dev/block/bootdevice/by-name /dev/block/mapper; do
    if [ -d "$d" ]; then
      echo "--- $d ---"
      ls -l "$d" 2>/dev/null || true
    fi
  done

  echo
  echo "=== MOUNTS ==="
  cat /proc/mounts 2>/dev/null || true

  echo
  echo "=== LOADED KERNEL MODULE NAMES ==="
  if [ -r /proc/modules ]; then
    awk '{print $1}' /proc/modules
  else
    echo "not readable (root may be required)"
  fi

  echo
  echo "=== NOTES ==="
  echo "IMEI, serial numbers, Android ID, accounts, and user files are intentionally excluded."
  echo "Some fields may be blank or inaccessible without root."
} > "$TMP"

mv "$TMP" "$OUT"
chmod 600 "$OUT" 2>/dev/null || true
echo "Report saved: $OUT"
echo "Review it before sharing. Do not add IMEI, serial number, or account data."
