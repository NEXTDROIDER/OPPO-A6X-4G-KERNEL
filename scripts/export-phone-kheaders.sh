#!/system/bin/sh
# Collect kernel headers and runtime build metadata from a rooted Android device.
set -eu

OUT="${1:-/sdcard/Download/tango32-kernel-dump-$(date +%Y%m%d-%H%M%S)}"

if [ "$(id -u)" != "0" ]; then
  echo "ERROR: root is required. Run with: su -c 'sh $0'" >&2
  exit 1
fi

mkdir -p "$OUT"
chmod 700 "$OUT"
echo "Output: $OUT"

copy_if_readable() {
  SRC="$1"
  DEST="$2"
  if [ -r "$SRC" ]; then
    if cat "$SRC" > "$OUT/$DEST" 2>/dev/null; then
      echo "OK: $SRC"
    else
      rm -f "$OUT/$DEST"
      echo "UNREADABLE: $SRC"
    fi
  else
    echo "MISSING: $SRC"
  fi
}

{
  echo "=== uname ==="
  uname -a
  echo
  echo "=== kernel release ==="
  uname -r
  echo
  echo "=== proc version ==="
  cat /proc/version 2>&1
  echo
  echo "=== Android properties ==="
  getprop 2>&1
} > "$OUT/device-info.txt"

copy_if_readable /sys/kernel/kheaders.tar.xz kheaders.tar.xz
copy_if_readable /proc/config.gz config.gz
if [ -s "$OUT/config.gz" ]; then
  if command -v gzip >/dev/null 2>&1; then
    gzip -dc "$OUT/config.gz" > "$OUT/kernel.config" 2>/dev/null || echo "Could not decompress /proc/config.gz"
  fi
fi

copy_if_readable /proc/cmdline kernel-cmdline.txt
copy_if_readable /proc/bootconfig bootconfig.txt
copy_if_readable /proc/modules proc-modules.txt
copy_if_readable /proc/mounts proc-mounts.txt
copy_if_readable /sys/kernel/notes kernel-notes.bin
copy_if_readable /sys/kernel/uevent_seqnum kernel-uevent-seqnum.txt

if [ -r /sys/firmware/devicetree/base/model ]; then
  tr '\000' '\n' < /sys/firmware/devicetree/base/model > "$OUT/device-tree-model.txt" 2>/dev/null || true
fi
if [ -r /sys/firmware/devicetree/base/compatible ]; then
  tr '\000' '\n' < /sys/firmware/devicetree/base/compatible > "$OUT/device-tree-compatible.txt" 2>/dev/null || true
fi

for BASE in /vendor/lib/modules /system/lib/modules /odm/lib/modules /vendor_dlkm/lib/modules /system_dlkm/lib/modules; do
  if [ -d "$BASE" ]; then
    NAME="$(echo "$BASE" | tr '/' '_')"
    find "$BASE" -maxdepth 2 -type f 2>/dev/null | sort > "$OUT/modules-files$NAME.txt" || true
    for META in modules.dep modules.alias modules.softdep modules.symbols modules.load modules.blocklist modules.options; do
      if [ -r "$BASE/$META" ]; then
        cat "$BASE/$META" > "$OUT/${NAME}_$META" 2>/dev/null || true
      fi
    done
  fi
done

{
  echo "=== Header archive status ==="
  if [ -s "$OUT/kheaders.tar.xz" ]; then
    echo "PRESENT: /sys/kernel/kheaders.tar.xz"
    ls -lh "$OUT/kheaders.tar.xz"
  else
    echo "NOT AVAILABLE: CONFIG_IKHEADERS may be disabled or access was denied."
  fi
  echo
  echo "=== Config status ==="
  if [ -s "$OUT/kernel.config" ]; then
    grep -E '^(CONFIG_IKHEADERS|CONFIG_MODULES|CONFIG_MODVERSIONS|CONFIG_LOCALVERSION)=' "$OUT/kernel.config" || true
  elif [ -s "$OUT/config.gz" ]; then
    echo "config.gz captured but gzip decompression unavailable or failed"
  else
    echo "/proc/config.gz is not available"
  fi
} > "$OUT/collection-status.txt"

echo
echo "Collection finished: $OUT"
echo "Review the files before sharing. The dump may contain device/build identifiers."
