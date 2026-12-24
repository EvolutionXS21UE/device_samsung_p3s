#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from universal2100
$(call inherit-product, device/samsung/universal2100-common/common.mk)

# Inherit from the proprietary version
$(call inherit-product, vendor/samsung/p3s/p3s-vendor.mk)

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Audio (stock G998BXXSJHZC2)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/audio_board_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_board_info.xml \
    $(LOCAL_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    $(LOCAL_PATH)/configs/audio/mixer_gains.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_gains.xml

# Camera - ID=50 is the 3x telephoto, ID=52 is the 10x periscope telephoto.
# Assign to a Make variable first so the comma isn't parsed as a $(call ...) separator.
P3S_CAMERA_EXTRA_IDS := 50,52
$(call soong_config_set,samsungCameraVars,extra_ids,$(P3S_CAMERA_EXTRA_IDS))

# Display
# Stock p3s firmware ships no displayconfig at all, so there is no panel ID to
# copy. Use the "default" fallback name, which DisplayDeviceConfig applies to
# any display regardless of its physical ID.
# TODO(p3s): retune the brightness map for the s6e3had panel (peak nits).
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/display/displayconfig.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/default.xml

# Recovery/vendor_boot firmware
# y792 = touchscreen, w9020 = S Pen digitizer, vl53l5 = laser AF
PRODUCT_COPY_FILES += \
    vendor/samsung/p3s/proprietary/vendor/firmware/y792_p3.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/y792_p3.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/y792_p3.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/y792_p3.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c0.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/w9020_p3_c0.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c0.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/w9020_p3_c0.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c1.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/w9020_p3_c1.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c1.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/w9020_p3_c1.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c2.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/w9020_p3_c2.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c2.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/w9020_p3_c2.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c3.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/w9020_p3_c3.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/w9020_p3_c3.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/w9020_p3_c3.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/p3_vl53l5.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/p3_vl53l5.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/p3_vl53l5.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/p3_vl53l5.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/p3_00_generic_xtalk_shape.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/p3_00_generic_xtalk_shape.bin \
    vendor/samsung/p3s/proprietary/vendor/firmware/p3_00_generic_xtalk_shape.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/p3_00_generic_xtalk_shape.bin

# Sensors (stock G998BXXSJHZC2)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
