# CPH2819 kernel source audit

**Audit status: no matching OPPO vendor source revision verified.**

## Confirmed device identity

- Commercial name: OPPO A6x 4G
- Model: CPH2819
- SoC family: Qualcomm Snapdragon 685 / SM6225
- The official OPPO specification page identifies CPH2819 as OPPO A6x. The device's reported running kernel release supplied for this project is:
  `5.15.197-android13-8-o-01072-gdf6fcd9bb084`

## Public OPPO SM6225 source branch checks

The following `Makefile` version fields were read directly from the named branches in `oppo-source/android_kernel_oppo_sm6225`:

| Branch | Makefile version |
|---|---:|
| `oppo/sm6225_u_14.0.1_oppo_a60` | 5.15.123 |
| `oppo/sm6225_v_15.0.0` | 5.15.149 |
| `oppo/sm6225_b_16.0` | 5.15.180 |
| `oppo/sm6225_v_15.0.2` | 5.15.180 |

None matches the device-reported 5.15.197 kernel. The A60-named branch is not evidence of CPH2819 support. These branches must not be treated as the device's source or used to generate a CPH2819 defconfig.

## Baseline and porting decision

- Android Common Kernel branch `android13-5.15-2026-03` remains a **candidate baseline only** because its version line matches 5.15.197.
- A matching version string does not prove matching vendor ABI, device tree, boot image layout, module set, or hardware support.
- No OPPO patch series has been accepted yet. Do not cherry-pick an entire older vendor branch or blindly transplant its config.
- The exact CPH2819 vendor source commit, matching defconfig, DTS/DTBO set, build configuration, and patch provenance remain unknown.

## Required evidence before enabling builds

1. Obtain the exact CPH2819 firmware package or official source drop corresponding to the installed build.
2. Identify the source commit from its kernel build metadata and compare it with the reported release.
3. Recover the actual defconfig and relevant fragments from the matching source/build artifacts.
4. Compare the vendor tree against the selected Android Common Kernel baseline; separate required OPPO/Qualcomm changes from unrelated device-specific changes.
5. Record every imported patch with origin, license, source revision, and applicability notes.
6. Build and inspect Image, modules, DTBs/DTBOs, symbol versions, and boot image packaging.
7. Keep flashing/release disabled until a tested recovery path and physical CPH2819 boot/peripheral validation exist.

## Safety gate

This repository remains a development scaffold. No bootable image, flashable ZIP, or device compatibility claim is authorized by this audit.
