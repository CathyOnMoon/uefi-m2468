# Building the m2468 firmware

Build through the UniXNU resolver with the device repository beside this checkout and the
UniXNU checkout:

```sh
git clone https://github.com/<owner>/uefi-m2468.git
git clone https://github.com/<owner>/Meizu21Note2MacOS.git
git clone https://github.com/UniXNU/UniXNU.git
cd UniXNU
./unixnu defconfig m2468_macos_defconfig -D ../Meizu21Note2MacOS
./unixnu build firmware --uefi ../uefi-m2468 -D ../Meizu21Note2MacOS
./unixnu bootimg --uefi ../uefi-m2468 --ramdisk none -D ../Meizu21Note2MacOS
```

The resolver runs the board preflight of `board.toml` (it fetches the device tree blob into
`Platforms/Meizu/m2468Pkg/FdtBlob/`), initializes the submodules the board lists (`Binaries`,
`Common/Mu`, `Common/Mu_OEM_Sample`, `Silicium-ACPI`, openssl), builds BaseTools of the pinned
`mu_basecore`, applies `Resources/MuPatches/Gic-Spurious.patch`, and runs the EDK II build with
`Platforms/Meizu/m2468Pkg/m2468.dsc`, AARCH64, CLANGPDB and the defines of
`board.toml [firmware.defines]`. `CLANG_BIN` needs matching `clang`, `lld-link`, `llvm-lib` and
`llvm-rc` (Homebrew `llvm` and `lld` of the same release).

Output: `Build/m2468Pkg/DEBUG_CLANGPDB/FV/SILICIUM_UEFI.fd`, exactly 0x300000 bytes.

The boot image is `gzip(BootShim + FD)` in an Android boot header v4 without ramdisk and
without an appended device tree (`Resources/Configs/m2468.toml`: `append_dtb = false`). The
payload is not part of it: the UniXNU device repository builds `payload.img`, a FAT volume that
is flashed to the `rawdump` partition and found by the UniXNU menu through the firmware's UFS,
partition and FAT drivers.

Host requirements and the firmware integration checklist are documented in the
[firmware integration guide](https://unixnu.com/porting/uefi-firmware).
