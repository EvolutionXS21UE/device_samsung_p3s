#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The Evolution X Project
# SPDX-License-Identifier: Apache-2.0
#

include device/samsung/p3s/p3s_common.mk

PRODUCT_NAME := lineage_p3s
PRODUCT_MODEL := SM-G998B

# Use the latest approved GMS identifiers from the stock G998BXXSJHZC2 firmware
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="p3sxxx-user 15 AP3A.240905.015.A2 G998BXXSJHZC2 release-keys" \
    BuildFingerprint=samsung/p3sxxx/essi:15/AP3A.240905.015.A2/G998BXXSJHZC2:user/release-keys \
    DeviceProduct=p3sxxx \
    SystemName=p3sxxx

# Define PDA property for camera
PRODUCT_SYSTEM_PROPERTIES += \
    ro.build.PDA=G998BXXSJHZC2

# Keep the vendor identity and Keymaster result intact by default. Existing
# explicit settings are read by Evolution's framework before these defaults.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.evolution.spoof.pif=false \
    ro.evolution.spoof.trickystore=false
