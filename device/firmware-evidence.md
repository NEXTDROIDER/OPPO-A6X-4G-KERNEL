# CPH2819 device evidence collection

This stage collects the identity and boot metadata from the **actual OPPO A6X 4G (CPH2819)**. It does not change partitions, modify the boot image, or flash anything.

## Run on the phone

Copy the repository to the phone, then run from its root:

```sh
sh scripts/collect-device-info.sh
```

Or choose an output path:

```sh
sh scripts/collect-device-info.sh /sdcard/Download/cph2819-device-report.txt
```

The report is created with restrictive permissions. Review it before sharing. It intentionally excludes IMEI, serial number, Android ID, accounts, and personal files. Some boot parameters and partition links may require root to read.

## What we need to verify

- Exact model and board/platform properties.
- Full build fingerprints and security patch level.
- Exact running kernel release and compiler/build string.
- Kernel command line and bootconfig, where readable.
- Device-tree model and compatible strings.
- Names of boot-related partitions and loaded module names.

## Firmware package handling

Do not flash a downloaded package as part of this investigation. Prefer the exact full OTA matching the phone's current region and installed build. A firmware archive from a third-party catalogue is not proof of authenticity. Preserve the original archive and record its source, filename, size, and SHA-256 before extracting anything.

For a full OTA containing `payload.bin`, the next offline step is to inspect its payload metadata and extract only the relevant images (`boot`, `vendor_boot`, `dtbo`, and, if present, `vendor_kernel_boot`) with a trusted payload dumper. Never substitute images from another CPH variant or another model.

## Stop conditions

- If the device model is not exactly `CPH2819`, stop and do not use this target profile.
- If the reported kernel release differs from the expected release, record the actual value; do not force a matching version string.
- Do not publish or flash an image until the source revision, configuration, DTBs, module ABI, boot layout, and recovery path are verified.
