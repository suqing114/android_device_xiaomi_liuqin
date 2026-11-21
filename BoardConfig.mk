#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Liuqin is an APQ/Wi-Fi-only tablet.
TARGET_IS_TABLET := true

# Security patch level
VENDOR_SECURITY_PATCH := 2026-04-01

# Inherit from xiaomi sm8450-common
include device/xiaomi/sm8450-common/BoardConfigCommon.mk

# Inherit from the proprietary version
include vendor/xiaomi/liuqin/BoardConfigVendor.mk

DEVICE_PATH := device/xiaomi/liuqin

# Sepolicy
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/system_ext/private
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/system_ext/public
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# VINTF
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    $(DEVICE_PATH)/framework_compatibility_matrix.xml

# MikuUI does not add the LineageOS HAL matrix on its own (vendor/lineage does);
# without it the vendor.lineage.health@2 / touch@1 instances fail the VINTF check.
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    hardware/lineage/interfaces/compatibility_matrices/compatibility_matrix.lineage.xml

# Kernel modules
liuqin_vendor_modules := \
    ktz8866.ko \
    nanosic_driver.ko \
    nt36532_touch.ko \
    ispv3_cam_dev.ko \
    ispv3_mfd_dev.ko

BOARD_VENDOR_KERNEL_MODULES_LOAD += $(liuqin_vendor_modules)

BOARD_RECOVERY_KERNEL_MODULES_LOAD += \
    ktz8866.ko \
    nanosic_driver.ko \
    nt36532_touch.ko
RECOVERY_KERNEL_MODULES := $(BOARD_RECOVERY_KERNEL_MODULES_LOAD)

# Properties
TARGET_ODM_PROP += $(DEVICE_PATH)/properties/odm.prop
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/properties/product.prop
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/properties/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/properties/vendor.prop

# Screen density
TARGET_SCREEN_DENSITY := 340

# ---------------------------------------------------------------------------
# MikuUI: prebuilt 6.6 kernel.
# MikuUI's kernel.mk cannot drive a Kleaf build, so the Kleaf dist output
# (cupid sm8450 6.6 + liuqin-LAB patches, target_product=liuqin) is packaged
# in device/xiaomi/liuqin-kernel (branch miku-6.6) by
# /opt/miku-cinderella/k66/pack66.py, which reproduces LineageOS kernel.mk's
# Kleaf module split: vendor_boot = BOOT_KERNEL_MODULES + deps, recovery =
# RECOVERY_KERNEL_MODULES + deps, system_dlkm = system_dlkm.modules.load,
# vendor_dlkm = every other module.
# ---------------------------------------------------------------------------
LIUQIN_KERNEL := device/xiaomi/liuqin-kernel

TARGET_KERNEL_PLATFORM_TARGET :=
# Header-only stand-in (version fields + headers_install from the Kleaf UAPI tarball)
TARGET_KERNEL_SOURCE := $(LIUQIN_KERNEL)/headers-src
TARGET_KERNEL_CONFIG := gki_defconfig
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_KERNEL_BAZEL_FLAGS :=
TARGET_KERNEL_VERSION := 6.6
TARGET_PREBUILT_KERNEL := $(LIUQIN_KERNEL)/Image
TARGET_PREBUILT_KERNEL_HEADERS := $(LIUQIN_KERNEL)/kernel-uapi-headers.tar.gz

BOARD_PREBUILT_DTBIMAGE_DIR := $(LIUQIN_KERNEL)/dtbs
BOARD_PREBUILT_DTBOIMAGE := $(LIUQIN_KERNEL)/dtbs/dtbo.img

# Do not strip the prebuilt modules: Kleaf already strips debug info, and
# stripping again drops the appended signatures of the GKI modules
# (libarc4.ko, rfkill.ko, ...). With CONFIG_MODULE_SIG_PROTECT the kernel then
# refuses them and first-stage parallel module loading hangs (black screen).
BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true
BOARD_DO_NOT_STRIP_VENDOR_KERNEL_RAMDISK_MODULES := true
BOARD_DO_NOT_STRIP_VENDOR_MODULES := true
BOARD_DO_NOT_STRIP_RECOVERY_MODULES := true

# Module lists are already resolved in the prebuilt dir.
BOOT_KERNEL_MODULES :=
RECOVERY_KERNEL_MODULES :=
# Recovery modules go into the recovery ramdisk (liuqin has a recovery partition).
BOARD_RECOVERY_KERNEL_MODULES := $(wildcard $(LIUQIN_KERNEL)/recovery/*.ko)
BOARD_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(LIUQIN_KERNEL)/recovery/modules.load))

BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(LIUQIN_KERNEL)/vendor_ramdisk/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat $(LIUQIN_KERNEL)/vendor_ramdisk/modules.load))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_BLOCKLIST_FILE := $(LIUQIN_KERNEL)/vendor_ramdisk/modules.blocklist

BOARD_VENDOR_KERNEL_MODULES := $(wildcard $(LIUQIN_KERNEL)/vendor_dlkm/*.ko)
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(LIUQIN_KERNEL)/vendor_dlkm/modules.load))
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(LIUQIN_KERNEL)/vendor_dlkm/modules.blocklist

BOARD_SYSTEM_KERNEL_MODULES := $(wildcard $(LIUQIN_KERNEL)/system_dlkm/*.ko)
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat $(LIUQIN_KERNEL)/system_dlkm/modules.load))
BOARD_SYSTEM_KERNEL_MODULES_BLOCKLIST_FILE := $(LIUQIN_KERNEL)/system_dlkm/modules.blocklist

# ---------------------------------------------------------------------------
# MikuUI liuqin customizations carried over from the 5.10 build
# ---------------------------------------------------------------------------
# Read-only partitions are EROFS (fstab.qcom / recovery.fstab keep ext4+erofs entries)
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/recovery.fstab

# Recovery display: the panel scans out portrait; minui must not rotate or flush
TARGET_RECOVERY_DEFAULT_ROTATION := ROTATION_NONE
TARGET_RECOVERY_OVERSCAN_PERCENT := 0
TARGET_RECOVERY_NO_INITIAL_MODSET_FLUSH := true
