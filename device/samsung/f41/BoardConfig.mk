#
# Copyright (C) 2024 The Android Open Source Project
# Copyright (C) 2024 The TWRP Open Source Project
# SPDX-License-Identifier: Apache-2.0
#
# Galaxy F41 / M21s (Exynos 9611). Kernel, boot header and partition values from the TeamWin
# android_device_samsung_f41 tree (Apache-2.0); the rest from OrangeFox_y2s.

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := exynos9611
TARGET_NO_BOOTLOADER := true

# Platform
TARGET_BOARD_PLATFORM := $(PRODUCT_PLATFORM)

# Kernel (prebuilt by HyOS990, scripts/exynos9611_kernel.sh; see prebuilt/origin.txt)
TARGET_KERNEL_ARCH := $(TARGET_ARCH)
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/$(BOARD_KERNEL_IMAGE_NAME)
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_KERNEL_CMDLINE := \
    androidboot.hardware=exynos9611 \
    loop.max_part=7
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS := \
    --dtb $(DEVICE_PATH)/prebuilt/dtb.img \
    --kernel_offset 0x00008000 \
    --ramdisk_offset 0x01000000 \
    --dtb_offset 0 \
    --os_version 17.0.0 \
    --tags_offset 0x00000100 \
    --header_version 2 \
    --board SRPSG30B004RU

BOARD_ROOT_EXTRA_FOLDERS := \
    carrier \
    data_mirror \
    efs \
    omr \
    optics \
    prism

# SELinux
BOARD_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy

# Android Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Partitions (from the stock F415F ZTO firmware, At30c/ShiStockModForSomeLowDevices target/m21s)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 61865984
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 71106560

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Dynamic partitions (LineageOS 24.0 values; a repartitioned phone has a larger super, whose metadata the
# recovery reads by itself)
BOARD_SUPER_PARTITION_SIZE := 6836715520
BOARD_SUPER_PARTITION_GROUPS := samsung_dynamic_partitions
BOARD_SAMSUNG_DYNAMIC_PARTITIONS_SIZE := 6832521216
BOARD_SAMSUNG_DYNAMIC_PARTITIONS_PARTITION_LIST := system odm product vendor

BOARD_PARTITION_LIST := $(call to-upper, $(BOARD_SAMSUNG_DYNAMIC_PARTITIONS_PARTITION_LIST))
$(foreach p, $(BOARD_PARTITION_LIST), $(eval BOARD_$(p)IMAGE_FILE_SYSTEM_TYPE := ext4))
$(foreach p, $(BOARD_PARTITION_LIST), $(eval TARGET_COPY_OUT_$(p) := $(call to-lower, $(p))))

# Encryption (metadata + FBE v2 of the LineageOS f41 vendor), with the TEEGRIS keymaster and a
# HIDL gatekeeper (scripts/import_tee.sh), as in OrangeFox_y2s. The TEEGRIS keymaster binds the
# keys to an OS version and patch level: a lower version or patch than the key's makes it refuse
# the key, a higher one makes TWRP upgrade it, which it does on a copy in /tmp. On the M21s
# (22/12/2026) the HyOS990 boot header says 17.0.0/2026-10 and the system 2026-11-01: 17.0.0 and
# 2026-11 here are equal or higher than both. The vendor patch is the LineageOS f41 vendor one.
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2026-11-01
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
VENDOR_SECURITY_PATCH := 2023-08-01
BOARD_USES_METADATA_PARTITION := true
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
# The TEE blobs only fit with an xz ramdisk (OrangeFox_y2s: 21.5 MB gzip, 13.0 MB xz).
BOARD_RAMDISK_USE_XZ := true
# The compressed ramdisk must stay at or below 16 MiB: S-Boot of the F41/M21s loads it at 0x89000000
# and then writes the device tree at 0x8a000000 ("Updating device tree @0x8a000000" in its log), over
# anything longer. The first image with the TEE files had 17,432,248 bytes: the kernel found the xz
# data corrupt, ran without its initramfs and panicked in exynos_gpu_cooling_init (22/12/2026). So
# no nano or NTFS-3G; the bash switches below did not remove OrangeFox's prebuilt sbin/bash, and
# fastbootd stays (device.mk, with a boot control HAL since 22/12/2026). Run 51012879804: 16,382,132
# bytes. The workflow refuses a larger ramdisk.
TW_EXCLUDE_NANO := true
TW_EXCLUDE_BASH := true

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := ABGR_8888
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
RECOVERY_SDCARD_ON_DATA := true
TARGET_USES_MKE2FS := true

# TWRP specific build flags
TW_DEVICE_VERSION := HyOS990
TW_THEME := portrait_hdpi
# max_brightness of the panel driver (EXTEND_BRIGHTNESS in ea8076_m31_param.h)
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel/brightness"
TW_MAX_BRIGHTNESS := 365
TW_DEFAULT_BRIGHTNESS := 200
TW_USE_SAMSUNG_HAPTICS := true
TW_NO_REBOOT_BOOTLOADER := true
TW_HAS_DOWNLOAD_MODE := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
TW_BACKUP_EXCLUSIONS := /data/fonts/files
TW_EXCLUDE_APEX := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_ENABLE_FS_COMPRESSION := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_LPDUMP := true
TW_INCLUDE_LPTOOLS := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
