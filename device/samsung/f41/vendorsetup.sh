#
# Copyright (C) 2024 The Android Open Source Project
# Copyright (C) 2024 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# For building with minimal manifest
export ALLOW_MISSING_DEPENDENCIES=true

# OrangeFox build variables for the Galaxy F41/M21s running HyOS990
# (https://gitlab.com/OrangeFox/infrastructure/doc/-/blob/main/dev/build_vars.md).
export OF_MAINTAINER="At30c"
# Whole numbers only (bootable/recovery/orangefox.mk); the HyOS990 name is in TW_DEVICE_VERSION.
export FOX_MAINTAINER_PATCH_VERSION=1

# 1080x2340 (19.5:9). Teardrop camera (Infinity-U) and rounded corners.
export OF_SCREEN_H=2340
export OF_STATUS_H=90
export OF_STATUS_INDENT_LEFT=48
export OF_STATUS_INDENT_RIGHT=48
export OF_CLOCK_POS=1
export OF_HIDE_NOTCH=1
export OF_ALLOW_DISABLE_NAVBAR=0

# No notification LED; the flashlight path is not mapped for this device yet.
export OF_USE_GREEN_LED=0
export OF_FLASHLIGHT_ENABLE=0

# No SEANDROIDENFORCE: the marker moves the AVB footer off the end of the image; with an unlocked
# bootloader it only hides a warning (measured on the S20+, OrangeFox_y2s).
export FOX_USE_SAMSUNG_SPECIAL=0

# Not a MIUI device: HyOS990 is HyperOS on Samsung hardware, without the Xiaomi bootloader flow.
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1

# Super partition tools (lpdump/lptools) for the logical partitions.
export OF_ENABLE_LPTOOLS=1

# Ramdisk at or below 16 MiB (S-Boot writes the device tree right after it; BoardConfig.mk): no bash
# and no nano editor.
export FOX_BUILD_BASH=0
export FOX_EXCLUDE_NANO_EDITOR=1
