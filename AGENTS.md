# Agent instructions

## Responsibility

This repository maintains the m2468 (Meizu 21 Note, SM8550) UEFI integration: the board
package `Platforms/Meizu/m2468Pkg`, its memory reservations, the driver lists, the boot shim
configuration and the firmware handoff to UniXNU and DarwinBoot. Everything else is the
upstream Mu-Silicium tree of UniXNU/uefi-sheng at the fork revision; change it only through
the board package.

## Required reading

1. Read `README.md`, `Building.md` and `Platforms/Meizu/m2468Pkg/PORTING.md`.
2. Read [firmware integration](https://unixnu.com/porting/uefi-firmware) and
   [Mu-Silicium layout](https://unixnu.com/porting/uefi-firmware#mu-silicium-layout).
3. Read the board notes of the two ports this package draws from:
   RiverKawa271828/uefi-m2381 (`Platforms/Meizu/m2381Pkg`) and leluo123/m2468-uefi
   (`Platforms/Meizu/m2468Pkg`, README with the Meizu ABL pitfalls).
4. Read the device repository `Meizu21Note2MacOS`: `AGENTS.md`, `docs/PITFALLS.md`,
   `docs/HARDWARE.md` and `board.toml [firmware]`.

## Rules

- Hardware values (addresses, sizes, panel geometry, memory reservations) come from this
  board's own sources: the mainline Linux device tree of m2468, the firmware notes of the
  Meizu ports, and observations recorded on the device. Quote the source next to the value.
- Observations made on the Meizu 20 (m2381) are inherited, not verified here, until a boot
  on the Meizu 21 Note confirms them; say so in comments.
- Keep the UniXNU modules (`UniXNU`, `UniXNUDxe`, `UniXNURamDiskDxe`, `DarwinBoot`) and the
  filesystem chain (`DiskIoDxe`, `PartitionDxe`, `Fat`, `EnglishDxe`, `UFSDxe`) in both the
  DSC and the FDF; the payload volume on `rawdump` is reachable only through them.
- Do not commit the device tree blob (`FdtBlob/*.dtb`, GPL board sources); the device
  repository fetches it with its SHA-256 before the build.
- Do not commit firmware extracted from a phone. The vendor DXE drivers come from the
  `Binaries` submodule (Project-Silicium/Device-Binaries, `mars` = SM8550).
- Record the build command, the revision, the FD size and every device observation in the
  firmware area of the device repository's `porting.toml`.

## Verification

Build through the UniXNU resolver (`Building.md`). Report the FD size (0x300000), the module
list of the firmware volume and the result of the device boot separately. A boot that shows
the firmware debug text or the UniXNU menu is stage 1 or 2 of the bring-up order; record it
with a photo under `evidence/<boot-id>/` of the device repository.

## Device porting record

The firmware area of the m2468 porting record (`Meizu21Note2MacOS/porting.toml`) holds the
handoff inputs, findings, evidence and completion criteria of this firmware. Update it with
every firmware change, following the [record guide](https://unixnu.com/porting/records).
