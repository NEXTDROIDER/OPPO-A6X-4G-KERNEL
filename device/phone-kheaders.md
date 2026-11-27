# Export kernel headers from the running OPPO A6x 4G

The script `scripts/export-phone-kheaders.sh` collects kernel headers when the running kernel exposes them through Linux `CONFIG_IKHEADERS`, plus build metadata useful for matching the Tango32 kernel tree.

## Run on the phone

Clone/download this repository, then run from a shell with root:

```sh
su -c 'sh /path/to/Tango32/scripts/export-phone-kheaders.sh'
```

Or choose an output directory:

```sh
su -c 'sh /path/to/Tango32/scripts/export-phone-kheaders.sh /sdcard/Download/tango32-kernel-dump'
```

The output is written to the selected directory. It may contain:
- `kheaders.tar.xz` — exported kernel headers, only if `/sys/kernel/kheaders.tar.xz` exists and is readable;
- `kernel.config` and `config.gz` — running kernel config, if `/proc/config.gz` is enabled;
- kernel release/version, Android properties, cmdline and bootconfig;
- Device Tree model/compatible strings;
- module lists and module dependency metadata.

## If kheaders.tar.xz is missing

The running kernel likely does not have `CONFIG_IKHEADERS` enabled, or Android security policy prevents access. The script cannot reconstruct private kernel source headers from the running kernel. In that case, use the exact matching vendor kernel source tree and its generated headers, or obtain a matching kernel development package/source drop.

## Important

These are headers exported by the running kernel, not the complete kernel source tree and not automatically a complete external-module build environment. Do not assume another kernel version or another device's headers are ABI-compatible. Keep the exact `uname -r`, config, compiler/build metadata and source revision together.

Review the dump before uploading or sharing it; Android build properties can reveal device/build identifiers.
