# !!!!! ONLY FOR OPPO A6X 4G !!!!!
# !!!!! ТОЛЬКО ДЛЯ OPPO A6X 4G !!!!!

> [!CAUTION]
> **DEVICE LOCK: OPPO A6X 4G — CPH2819 ONLY.**
> **БЛОКИРОВКА УСТРОЙСТВА: ТОЛЬКО OPPO A6X 4G — CPH2819.**
>
> Do not flash, install, or test builds from this repository on any other phone.
> Не прошивайте, не устанавливайте и не тестируйте сборки этого репозитория на других телефонах.

**Target device:** OPPO A6X 4G  
**Target model:** `CPH2819`  
**Kernel family:** Android 13 / Linux 5.15 (target baseline under investigation)  
**Project:** independent Tango32 kernel port for this device only.

[Русская версия](README.ru.md)

---

## Project status

<kbd>EARLY DEVELOPMENT — NOT READY TO FLASH</kbd>

This repository is a clean project scaffold. It does not yet contain a complete kernel source tree, a device-tested configuration, or a flashable image/ZIP. No compatibility or boot success is claimed.

The planned approach is to start from the Android Common Kernel 5.15.197 baseline, audit OPPO SM6225 vendor changes, and port only the changes required by the OPPO A6X 4G (CPH2819). The exact vendor source revision, device configuration, boot image integration, and ABI compatibility must be verified before producing a release. The initial [CPH2819 source audit](device/source-audit.md) found that the checked public OPPO SM6225 branches are older than the device-reported 5.15.197 kernel; none is accepted as the device source.

## Non-negotiable device restriction

- **Supported target: OPPO A6X 4G (CPH2819) only.**
- Other OPPO A6/A-series models are not automatically compatible.
- Similar chipset, Android version, or kernel version does not establish compatibility.
- Builds must not be advertised as universal.
- A release must not be published until it has been tested on a physical CPH2819 and its exact kernel/build identity is documented.

## Planned layout

```text
.
├── .github/workflows/   # repository guard checks
├── configs/             # CPH2819 kernel configuration
├── device/              # target identity and compatibility notes
├── patches/
│   ├── android/
│   ├── oppo/
│   ├── sm6225/
│   └── kernelsu/
├── scripts/             # patch and build helpers
└── kernel/              # kernel source (added after source audit)
```

## Development rules

1. Keep upstream Android Common Kernel, OPPO vendor changes, device-specific changes, and KernelSU changes in separate patch groups.
2. Record the origin and license of every imported patch.
3. Apply patches in a deterministic, ordered series; stop on the first conflict.
4. Never spoof `LOCALVERSION` or `uname -r` to bypass compatibility checks.
5. Preserve a known-good stock boot image and recovery path before any device testing.
6. Do not publish a flashable artifact until build, boot, modules, touch, display, charging, audio, cameras, sensors, Wi-Fi, and mobile connectivity have been validated on CPH2819.

## Safety

Kernel flashing can permanently disable a device or cause data loss. Use only artifacts explicitly released for **OPPO A6X 4G (CPH2819)**. The maintainers provide no guarantee of compatibility or recovery.

## License

No license for the kernel source or imported patches is implied by this scaffold. Each component's original license must be preserved.