# SPDX-License-Identifier: Apache-2.0

ifeq ($(wildcard vendor/samsung/p3sks/variant.mk),)
$(error Run device/samsung/p3s/korea/prepare.py with Korean stock firmware first)
endif

# Put Korean files before the inherited vendor copies. Android keeps the
# first PRODUCT_COPY_FILES entry for each destination.
include vendor/samsung/p3sks/variant.mk
DEVICE_PACKAGE_OVERLAYS += device/samsung/p3s/korea/overlay

include device/samsung/p3s/p3s_common.mk

PRODUCT_NAME := lineage_p3sks
PRODUCT_MODEL := SM-G998N
PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceProduct=p3sksx \
    SystemName=p3sksx

PRODUCT_SYSTEM_PROPERTIES += ro.build.PDA=G998NKSSCHZA9

# init.baseband.rc configures the modem and selects ss. The Samsung
# secril_config_svc init trigger mirrors this into ro.telephony.sim_slots.count.
PRODUCT_VENDOR_PROPERTIES += ro.vendor.multisim.simslotcount=1
PRODUCT_SOONG_NAMESPACES += vendor/samsung/p3sks
PRODUCT_PACKAGES += libsn100u_fw_p3sks
