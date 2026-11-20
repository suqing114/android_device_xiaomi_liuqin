#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_MIKU_BUILD_VARIANT := UNOFFICIAL
MIKU_GAPPS := true

# Builder / maintainer (ro.miku.maintainer); versioning.mk falls back to BuildBot when empty.
MIKU_MASTER := suqing114

# Inherit from liuqin device
$(call inherit-product, device/xiaomi/liuqin/device.mk)

# MikuUI tablet product configuration
$(call inherit-product, vendor/miku/build/product/miku_product_tab.mk)

PRODUCT_NAME := miku_liuqin
PRODUCT_DEVICE := liuqin
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := Xiaomi Pad 6 Pro

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="liuqin-user 15 AQ3A.250226.002 OS3.0.7.0.VMYCNXM release-keys" \
    BuildFingerprint=Xiaomi/liuqin/miproduct:15/AQ3A.250226.002/OS3.0.7.0.VMYCNXM:user/release-keys \
    DeviceProduct=liuqin \
    SystemName=liuqin

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi
