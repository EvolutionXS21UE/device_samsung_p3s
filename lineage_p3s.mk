#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The Evolution X Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from p3s device
$(call inherit-product, device/samsung/p3s/device.mk)

# Inherit from common Evolution X / Lineage configuration
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Evolution X configuration
EVO_BUILD_TYPE := Unofficial
WITH_GMS := true
TARGET_ENABLE_BLUR := true
SURFACE_FLINGER_BOOST := true

# Display: WQHD+ (1440x3200) + 120 Hz adaptive panel
TARGET_SCREEN_WIDTH := 1440
TARGET_SCREEN_HEIGHT := 3200
TARGET_BOOT_ANIMATION_RES := 1440

$(call soong_config_set,surfaceflinger,frame_rate_category_high,120)

PRODUCT_NAME := lineage_p3s
PRODUCT_DEVICE := p3s
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-G998B
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung

# Use the latest approved GMS identifiers from the stock G998BXXSJHZC2 firmware
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="p3sxxx-user 15 AP3A.240905.015.A2 G998BXXSJHZC2 release-keys" \
    BuildFingerprint=samsung/p3sxxx/essi:15/AP3A.240905.015.A2/G998BXXSJHZC2:user/release-keys \
    DeviceProduct=p3sxxx \
    SystemName=p3sxxx

# Define PDA property for camera
PRODUCT_SYSTEM_PROPERTIES += \
    ro.build.PDA=G998BXXSJHZC2
