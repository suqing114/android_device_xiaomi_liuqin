#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Liuqin is an APQ/Wi-Fi-only tablet.
TARGET_IS_TABLET := true

# Inherit from xiaomi sm8450-common
# MikuUI: fstab with EROFS entries. PRODUCT_COPY_FILES is first-wins, so this
# must stay before the sm8450-common inherit (which copies its ext4-only fstab).
PRODUCT_COPY_FILES +=     $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.qcom     $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.qcom     $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.qcom

$(call inherit-product, device/xiaomi/sm8450-common/common.mk)

# Inherit from the proprietary version
$(call inherit-product, vendor/xiaomi/liuqin/liuqin-vendor.mk)

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxxhdpi

# API
PRODUCT_SHIPPING_API_LEVEL := 33

# Audio
$(call soong_config_set_bool,qtiaudio,pal_cirrus_calibration,true)

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/mixer_paths_waipio_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_cape/mixer_paths_waipio_mtp.xml

# Boot animation
TARGET_SCREEN_HEIGHT := 2880
TARGET_SCREEN_WIDTH := 1800

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init.liuqin.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.liuqin.rc

# Carrier
PRODUCT_VENDOR_PROPERTIES += \
    ro.carrier=wifi-only

# GMS
WITH_GMS_COMMS_SUITE := false

# Permissions
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/disabled_features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/disabled_features.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml

# Overlays
PRODUCT_PACKAGES += \
    ApertureResLiuqin \
    FrameworksResLiuqin \
    LineageSdkResLiuqin \
    SettingsProviderResLiuqin \
    SettingsResLiuqin \
    SystemUIResLiuqin \
    WifiResLiuqin

# Product characteristics
PRODUCT_CHARACTERISTICS := tablet,nosdcard

# Recovery
$(call soong_config_set_bool,recovery,target_recovery_uses_qti_drm,true)

PRODUCT_COPY_FILES += \
    vendor/xiaomi/liuqin/proprietary/vendor/firmware/novatek_nt36532_m81_fw_csot.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/novatek_nt36532_m81_fw_csot.bin \
    vendor/xiaomi/liuqin/proprietary/vendor/firmware/novatek_nt36532_m81_fw_tm.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/novatek_nt36532_m81_fw_tm.bin

# Keyboard and device parts
PRODUCT_PACKAGES += \
    LiuqinParts \
    vendor.lineage.keyboard-service.liuqin

PRODUCT_PACKAGES_DEBUG += vendor.lineage.keyboard-client.liuqin

PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/idc/,$(TARGET_COPY_OUT_SYSTEM_EXT)/usr/idc/)

# Touchpad configuration
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/keyboards/,$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/input/keyboards/)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# ---------------------------------------------------------------------------
# MikuUI liuqin customizations carried over from the 5.10 build
# ---------------------------------------------------------------------------
# Recovery: themed UI assets come from recovery/root (copied by the build),
# /data decryption helper, and the KeyMint declaration recovery needs to talk to
# the vendor KeyMint service fbe_helper starts.
PRODUCT_PACKAGES += fbe_helper
PRODUCT_COPY_FILES +=     vendor/xiaomi/sm8450-common/proprietary/vendor/etc/vintf/manifest/android.hardware.security.keymint-service-qti.xml:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/vintf/manifest/keymint-recovery.xml

# Recovery touch firmware also in the kernel's direct-load path
PRODUCT_COPY_FILES +=     $(foreach f,fw_csot fw_tm mp_csot mp_tm,         vendor/xiaomi/liuqin/proprietary/vendor/firmware/novatek_nt36532_m81_$(f).bin:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/novatek_nt36532_m81_$(f).bin)

# Tablet
PRODUCT_COPY_FILES +=     frameworks/native/data/etc/android.software.freeform_window_management.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.freeform_window_management.xml     $(LOCAL_PATH)/configs/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml
$(call inherit-product, $(SRC_TARGET_DIR)/product/window_extensions.mk)
PRODUCT_PRODUCT_PROPERTIES +=     ro.setupwizard.rotation_locked=false

# Wi-Fi only: drop telephony apps; SecureElement has no backing HAL
PRODUCT_PACKAGES +=     RemoveTelephonyPackages     liuqin_overrides

# Launcher3 overlay and MikuUI maintainer info
PRODUCT_PACKAGES +=     LiuqinLauncher3
DEVICE_PACKAGE_OVERLAYS +=     $(LOCAL_PATH)/overlay-miku

# Mutual Transfer Alliance (Xiaomi / OPPO / vivo cross-brand transfer) via CatShare
PRODUCT_PACKAGES +=     CatShare
