##
#  Copyright (c) 2011 - 2022, ARM Limited. All rights reserved.
#  Copyright (c) 2014, Linaro Limited. All rights reserved.
#  Copyright (c) 2015 - 2020, Intel Corporation. All rights reserved.
#  Copyright (c) 2018, Bingxing Wang. All rights reserved.
#  Copyright (c) Microsoft Corporation.
#  Copyright (c) 2026, Meizu 21 Note UEFI contributors.
#
#  SPDX-License-Identifier: BSD-2-Clause-Patent
##
#
# Meizu 21 Note (m2468, M468Q), Qualcomm SM8550 (Kailua).
#
# Skeleton: Platforms/Meizu/m2381Pkg of RiverKawa271828/uefi-m2381 (Meizu 20,
# 2026-10-30), which carries the UniXNU boot manager and the DarwinBoot XNU
# loader beside the vendor DXE drivers of Binaries/mars. Board differences:
# panel 1264x2780 (leluo123/m2468-uefi), SMBIOS, the SPMI arbiter probe and
# the m2468 device tree blob. Built through the UniXNU resolver
# ("unixnu build firmware --uefi <this checkout>"): EDK II build, AARCH64,
# CLANGPDB, -D FD_BASE/FD_SIZE/FD_BLOCKS/DEVICE_MODEL from Resources/Configs/m2468.toml
# and board.toml [firmware.defines].
#

################################################################################
#
# Defines Section - statements that will be processed to create a Makefile.
#
################################################################################
[Defines]
  PLATFORM_NAME                  = m2468
  PLATFORM_GUID                  = 62678BF6-EC1C-4BDE-BE87-1250B64A2E97
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/m2468Pkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = RELEASE|DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = m2468Pkg/m2468.fdf
  USE_CUSTOM_DISPLAY_DRIVER      = 0

  #
  # 0 = SM8550-AB
  # 1 = SM8550-AC
  #
  SOC_TYPE                       = 0

!include KailuaPkg/KailuaPkg.dsc.inc

[PcdsFixedAtBuild]
  #
  # DDR Memory
  #
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  #
  # UEFI Stack
  #
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0xA760D000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  #
  # SMBIOS
  #
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Meizu"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"MEIZU 21 Note"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"m2468"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"M468Q"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"meizu21note"

  #
  # Simple Frame Buffer: the panel the bootloader leaves scanning out
  # (Tianma ILI7838E, 1264x2780, 32 bpp). SerialPortLib is FrameBufferSerialPortLib,
  # so the firmware log is drawn on this framebuffer.
  #
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1264
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2780
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferDelay|0
  # m2381 recipe: INFO level on screen without DEBUG_BLKIO (0x400); 0x80001446 had
  # dropped 0x800 (GCD) by mistake.
  gEfiMdePkgTokenSpaceGuid.PcdDebugPrintErrorLevel|0x80001846

  #
  # Platform PEI
  #
  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"

[LibraryClasses]
  SerialPortLib|Silicon/Silicium/SiliciumPkg/Library/FrameBufferSerialPortLib/FrameBufferSerialPortLib.inf

  #
  # Memory Libraries
  #
  MemoryMapLib|m2468Pkg/Library/MemoryMapLib/MemoryMapLib.inf

  #
  # QCOM Libraries
  #
  ConfigurationMapLib|m2468Pkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf

[Components]
  #
  # Board drivers
  #
  # SPMI arbiter probe / cleanup (runs before SPMIDxe; leluo123/m2468-uefi)
  m2468Pkg/Drivers/SpmiResetDxe/SpmiResetDxe.inf

  # UniXNU boot manager, boot option registrar, XNU loader, initrd block device
  # and the QR log exporter (Advanced Logger not integrated yet; AdvancedLogDxe is
  # listed once that is). The XNU loader is part of the firmware: a driver loaded
  # from a volume is refused by the image verification of this build.
  UniXNUPkg/Application/UniXNU/UniXNU.inf
  UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf
  UniXNUPkg/Driver/UniXNURamDiskDxe/UniXNURamDiskDxe.inf
  DarwinBootPkg/Driver/DarwinBoot.inf

[LibraryClasses]
  UniXNULib|UniXNUPkg/Library/UniXNULib/UniXNULib.inf
  FdtLib|MdePkg/Library/BaseFdtLib/BaseFdtLib.inf
