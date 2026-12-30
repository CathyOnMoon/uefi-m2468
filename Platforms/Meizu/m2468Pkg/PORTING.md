# m2468 firmware platform

Meizu 21 Note (m2468, M468Q), Qualcomm SM8550 (Kailua). The platform uses the Kailua package
support (`KailuaPkg/KailuaPkg.dsc.inc`) and the SM8550 vendor DXE drivers of `Binaries/mars`.
UniXNU supplies the boot application, the boot option registrar, the initrd block device and
the DarwinBoot XNU loader.

## Where the package comes from

| Part | Source | Status |
| --- | --- | --- |
| DSC/FDF skeleton, APRIORI.inc, DXE.inc, RAW.inc, MemoryMapLib, ConfigurationMapLib | RiverKawa271828/uefi-m2381 `Platforms/Meizu/m2381Pkg` (2026-10-30) | Meizu 20 boots with it |
| Panel 1264x2780, SMBIOS, FdtBlob name | leluo123/m2468-uefi `Platforms/Meizu/m2468Pkg` | Linux boots with it on m2468 |
| `UniXNUPkg/*`, `DarwinBootPkg/*` in the DSC and FDF | UniXNU firmware integration guide; sheng and m2381 packages | builds on sheng and m2381 |
| `UfsWakeDxe` | m2381Pkg (earlier revision) | in the tree, not in the volume: the 2026-10-30 m2381 package does not list it |

One choice differs from leluo123's m2468 package on purpose:

- `PcdDebugPrintErrorLevel` is `0x80001846` (m2381 recipe) rather than `0xFFFFFFFF`, so the
  on-screen log stays readable.

## Vendor driver notes

- `PmicDxeLa` is out of the volume (boot 1 of 2026-12-30, stage E4): the firmware gets through
  SEC and the DXE core, then `PmicDxe.dll` calls into `SPMI.dll` and dies with a synchronous
  exception at `0xC46BD840` (SPMI.dll+0x3840; image lines `SPMI/SPMI/EB/LA/SPMI.inf(258)`,
  `PmicDxe/LA/PmicDxe.inf(4452)`, `DxeMain.inf(2463)`), and the log stays on the panel. This
  is the crash leluo123 documented for this phone (`04_突破报告`: the m2468 ABL hands over an
  SPMI arbiter it never configured; "PmicDxe 崩溃会挡住后续一切 — 先关 PmicDxe"). His working
  package keeps `PmicDxe` out of DXE.inc and APRIORI.inc; this package now does the same.
  The Meizu 20 package keeps `PmicDxeLa` in and boots, so the difference is in the ABL handover,
  not in the driver. Cost: no PMIC protocols at all. The prebuilt `ButtonsDxe` is in the apriori
  list but is never dispatched: its DEPEX needs `4BC5C6D7-…` and `9BA45B66-…`, which only
  `PmicDxeLa` installs (artifact analysis of 2026-12-30), and the driver reads the keys from
  the PMIC SDAM over SPMI. Boot 3 therefore shows `[Bds] Connect ConIn failed - Not Found!!!`
  and the menu has no key input; leluo123's note that the driver faults without
  `PmicGpioProtocol` is not what happens here - it does not run.
- `SpmiResetDxe` is gone from the package (boot 2 of 2026-12-30): the probe's read of the SPMI
  channel registers at `0x0C500008` takes a synchronous external abort (ESR 0x96000010, FAR
  0xC500008; the core and cnfg reads before it did not fault), and the DXE exception handler
  ends in `CpuDeadLoop`, so nothing after it ran: the drivers outside the apriori list, BDS
  and the UniXNU menu never started. That read is also the direct proof that the arbiter is
  not usable in the state the ABL leaves it.

## Reading the on-screen log

Silicium's `FrameBufferSerialPortLib` does not scroll: when the panel is full it wraps to the
top and overwrites the oldest lines, clearing the line it writes and the next one. A photo of
the panel is therefore a ring: the lines below the blank separator are the oldest, read down
to the bottom edge, then continue from the top edge down to the blank line for the newest.
About 115 lines of 70 characters fit (1264x2780, font scale 2). Photograph the whole panel in
two overlapping halves; a photo of the lower part alone shows the oldest lines.

## Vendor binaries pin

The `Binaries` submodule (Project-Silicium/Device-Binaries) is pinned to `036ba9f7`, the
revision of uefi-m2381, not to uefi-sheng's `a1501e0c`: at `a1501e0c` the `mars/` directory is
gone (Device-Binaries was reorganised; sheng now takes its drivers from `Binaries/sheng`), and
the EDK II build stops at the first missing `Binaries/mars/.../EnvDxe.inf` (first CI run of
this package, 2026-12-30). All 96 `Binaries/mars` paths this package references exist at
`036ba9f7`. The other five submodules keep the uefi-sheng pins, which are identical to the
m2381 ones. Re-evaluate the pin when this package moves to the source-built QcomPkg drivers.

## Memory and firmware inputs

The static memory map is the m2381 one: UEFI stack at `0xA7000000-0xA7F00000`, the 3 MiB FD at
`0xA7100000`, the kernel window `0xA8000000+0x10000000`, display reserved
`0xB8000000+0x2B00000`, TZApps `0xD8800000+0x7400000`. It lists three stock no-map regions
inside the RamManagerDxe gap (`ADSP MHI 0x81F00000`, `Global Sync 0x82600000`,
`TZ Stat 0x82700000`): without them an EFI allocation can land on an XPU-fenced page and die
with a synchronous external abort (m2381 observation, 2026-10-30). Whether the m2468 runtime
tree carries the same three regions is to be confirmed from its own device tree.

Runtime memory banks and reserved regions of m2468 (from the bootloader-filled tree of the
mainline Linux port) are recorded in the device repository (`docs/HARDWARE.md`,
`dts/m2468.dts`).

## Display

`USE_CUSTOM_DISPLAY_DRIVER = 0`: the bootloader leaves the splash framebuffer scanning out and
`SimpleFbDxe` publishes GOP on it (`PcdFrameBufferWidth 1264`, `PcdFrameBufferHeight 2780`,
32 bpp). `SerialPortLib` is `FrameBufferSerialPortLib`, so the firmware log is drawn on the
panel. The Tianma ILI7838E panel needs no re-initialization as long as this scanout is kept.

## Boot image

`Resources/Configs/m2468.toml`: BootShim requires the ARM64 kernel header, the Gunyah
watchdog stays disabled (`disable_gunyah_watchdog = true`), the kernel field is gzip, no device
tree is appended (`append_dtb = false`: the Meizu ABL supplies its own tree), boot header v4.
The FD is loaded at `0xA7100000` with size `0x300000`.

## Device tree

`EmbeddedPkg/Drivers/DtPlatformDxe` installs `FdtBlob/sm8550-meizu-21note.dtb`, the board tree
of the mainline Linux port. The blob is compiled from GPL board sources and is therefore not
committed; `FdtBlob/Source.txt` explains how the device repository fetches it before the build.

## Verification report

Boot 1 (2026-12-30, boot_b, image of CI run 52681280841): SEC and DXE core run, debug text on the splash framebuffer, crash in PmicDxeLa -> SPMIDxe (see above). Flashing boot_b resets slot b to retry-count 7 and clears its unbootable flag. Record, in this order: the FD size and module list of
the first build, the first boot (firmware text or UniXNU menu on the panel), the firmware log
(QR export once the Advanced Logger is integrated), the UFS read of the `rawdump` payload
volume, and the DarwinBoot handoff.
