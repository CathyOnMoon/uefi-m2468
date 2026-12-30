# uefi-m2468

UEFI platform integration for the **Meizu 21 Note** (m2468, M468Q, Qualcomm SM8550), using
Project Silicium (Mu-Silicium) and Project Mu. It is a fork of
[UniXNU/uefi-sheng](https://github.com/UniXNU/uefi-sheng) that adds the board package of this
phone; everything outside `Platforms/Meizu/m2468Pkg` and `Resources/Configs/m2468.toml` is the
upstream tree at the revision recorded in the device repository.

The firmware is the stage between the Android bootloader and macOS: it keeps the panel the
bootloader lit, wakes UFS, reads the FAT payload volume on the `rawdump` partition and starts the
UniXNU boot menu and DarwinBoot, the XNU loader. Flyme stays untouched on slot a: the image built
from this repository is flashed to `boot_b` only.

- Board package: [`Platforms/Meizu/m2468Pkg/PORTING.md`](Platforms/Meizu/m2468Pkg/PORTING.md)
- Device repository (board.toml, kernel, payload, flashing): `Meizu21Note2MacOS`
- Build: [Building.md](Building.md), through the UniXNU resolver
- Firmware integration guide: <https://unixnu.com/porting/uefi-firmware>

## What is where

```
Platforms/Meizu/m2468Pkg/
  m2468.dsc / m2468.fdf / m2468.dec   platform description (KailuaPkg, SM8550)
  Include/APRIORI.inc, DXE.inc, RAW.inc   driver lists: Binaries/mars vendor DXE drivers,
                                          UFS + Partition + FAT, UniXNU, UniXNUDxe,
                                          UniXNURamDiskDxe, DarwinBoot, SimpleFbDxe
  Library/MemoryMapLib/               static memory map (from m2381Pkg)
  Library/ConfigurationMapLib/        QcomPkg configuration map
  Drivers/SpmiResetDxe/               SPMI arbiter probe (from leluo123/m2468-uefi)
  Drivers/UfsWakeDxe/                 UFS wake sequence of the Meizu 20 port; not in the volume
  FdtBlob/                            the board tree blob, fetched before the build (Source.txt)
Resources/Configs/m2468.toml          BootShim and boot image parameters
```

## Status

Nothing has been built or booted from this repository yet. The package is assembled from two
ports that run on Meizu phones: the Meizu 20 UEFI port of RiverKawa271828 (with the UniXNU menu
and DarwinBoot) and the Meizu 21 Note mainline Linux port of leluo123 (panel size, SPMI probe,
device tree blob). The first firmware build and the first boot are the next steps; see
`docs/STATE.md` of the device repository.

## Credits

[Microsoft](https://github.com/microsoft/) for [Project Mu](https://microsoft.github.io/mu/),
which powers this project. <br>
[WOA-Project](https://github.com/WOA-Project/) for
[mu_andromeda_platforms](https://github.com/WOA-Project/mu_andromeda_platforms/), used as the
base of Mu-Silicium. <br>
[Project Aloha](https://github.com/Project-Aloha/) for
[mu_aloha_platforms](https://github.com/Project-Aloha/mu_aloha_platforms/), used as a reference
for some SoCs. <br>
[UniXNU](https://github.com/UniXNU/) for the boot application, the XNU loader and the sheng
firmware this fork starts from. <br>
[RiverKawa271828](https://github.com/RiverKawa271828/) for the Meizu 20 (m2381) board package
and [leluo123](https://github.com/leluo123/) for the Meizu 21 Note (m2468) Linux port whose
board package and notes this package draws on.

## License

All code except drivers in `GPLDrivers`, `GPLApplications` and `GPLLibrary` directories is
licensed under BSD-2-Clause-Patent. GPL drivers are licensed under `GPLv2` or later.
