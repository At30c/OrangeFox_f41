#
# Copyright (C) 2024 The Android Open Source Project
# Copyright (C) 2024 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# VNDK
PRODUCT_TARGET_VNDK_VERSION := 30

# API
PRODUCT_SHIPPING_API_LEVEL := 29

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# fastbootd is not added here any more (22/12/2026), but the TWRP base still builds it for dynamic
# partitions (system/bin/fastbootd is in the run 51012879804 ramdisk). Without a boot control HAL in
# the recovery it only sees metadata slot 0 of the HyOS990 virtual A/B layout (HyOS990
# docs/wifi-display.md): do not flash logical partitions with it until the recovery has one.

# Screen
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2340
