#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/p3s

# Kernel Modules
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules.load))
BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD :=  $(strip $(shell cat $(DEVICE_PATH)/modules.load.recovery))
BOOT_KERNEL_MODULES := $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD)
RECOVERY_KERNEL_MODULES := $(BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD)
BOARD_VENDOR_KERNEL_MODULES_LOAD := input_booster_lkm.ko

# Screen density
TARGET_SCREEN_DENSITY := 560

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# OTA assert
TARGET_OTA_ASSERT_DEVICE := p3s

# Inherit from universal2100
include device/samsung/universal2100-common/BoardConfigCommon.mk

# Inherit from the proprietary version
include vendor/samsung/p3s/BoardConfigVendor.mk

ifeq ($(TARGET_PRODUCT),lineage_p3sks)
$(call soong_config_set,universal2100,sn100u_firmware,p3sks)
# Keep the Exynos 2100 base DTB. Use the matching AP overlays instead of
# generating a DTBO image from p3s_eur_openx_* for the Korean product.
BOARD_KERNEL_SEPARATED_DTBO := false
BOARD_DTBO_CFG :=
BOARD_PREBUILT_DTBOIMAGE := vendor/samsung/p3sks/dtbo.img
TARGET_RELEASETOOLS_EXTENSIONS := vendor/samsung/p3sks
ifeq ($(wildcard $(TARGET_RELEASETOOLS_EXTENSIONS)/releasetools.py),)
$(error Missing Korean OTA checks. Run device/samsung/p3s/korea/prepare.py first)
endif
endif
