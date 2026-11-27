#!/system/bin/sh
# Read-only dump of Android boot-related partitions for Tango32 kernel analysis.
# Run as root. Does not write to or modify any block device.
set -eu

OUT="${1:-/sdcard/Download/tango32-oppo-a6x-dump}"
mkdir -p "$OUT"
chmod 700 "$OUT"

if [ "$(id -u)" != "0" ]; then
  echo "ERROR: root required. Run: su -c 'sh $0'" >&2
  exit 1
fi

echo "Tango32 OPPO A6x boot partition dumper"
echo "Output: $OUT"

{
  echo "=== Device / kernel ==="
  getprop ro.product.model 2>/dev/null || true
  getprop ro.product.device 2>/dev/null || true
  getprop ro.build.fingerprint 2>/dev/null || true
  getprop ro.boot.slot_suffix 2>/dev/null || true
  uname -a
  echo
  echo "=== Boot metadata ==="
  cat /proc/cmdline 2>/dev/null || true
  cat /proc/bootconfig 2>/dev/null || true
} > "$OUT/device-info.txt"

: > "$OUT/partition-map.txt"
FOUND=0

for BASE in /dev/block/by-name /dev/block/bootdevice/by-name /dev/block/platform/*/by-name; do
  [ -d "$BASE" ] || continue
  echo "=== $BASE ===" >> "$OUT/partition-map.txt"
  ls -l "$BASE" >> "$OUT/partition-map.txt" 2>&1 || true

  for NAME in boot boot_a boot_b vendor_boot vendor_boot_a vendor_boot_b dtbo dtbo_a dtbo_b vendor_kernel_boot vendor_kernel_boot_a vendor_kernel_boot_b init_boot init_boot_a init_boot_b recovery recovery_a recovery_b; do
    NODE="$BASE/$NAME"
    [ -e "$NODE" ] || continue
    REAL="$(readlink -f "$NODE" 2>/dev/null || echo "$NODE")"
    [ -b "$REAL" ] || continue

    DEST="$OUT/$NAME.img"
    if [ -s "$DEST" ]; then
      continue
    fi

    echo "Dumping $NODE -> $DEST"
    if dd if="$REAL" of="$DEST" bs=4M 2>"$OUT/$NAME.dd.log"; then
      chmod 600 "$DEST"
      SIZE="$(wc -c < "$DEST" | tr -d ' ')"
      if [ "$SIZE" -gt 0 ]; then
        echo "OK $NODE $SIZE bytes" | tee -a "$OUT/dump-status.txt"
        FOUND=$((FOUND + 1))
      else
        rm -f "$DEST"
        echo "EMPTY $NODE" | tee -a "$OUT/dump-status.txt"
      fi
    else
      rm -f "$DEST"
      echo "FAILED $NODE (see $NAME.dd.log)" | tee -a "$OUT/dump-status.txt"
    fi
  done
done

if [ "$FOUND" -eq 0 ]; then
  echo "No boot-related partitions found through standard by-name paths." | tee "$OUT/dump-status.txt"
  echo "Inspect partition-map.txt and provide it for adapting the script."
fi

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$OUT" && sha256sum *.img 2>/dev/null > SHA256SUMS || true)
fi

echo
echo "Dump complete: $OUT"
echo "Only boot-related partitions were read. No flashing or partition writes were performed."
echo "Review device-info.txt before sharing; it contains build identifiers."
