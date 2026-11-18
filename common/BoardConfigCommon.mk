# Shared by a3lte / a3ulte / a33g. The including BoardConfig.mk sets DEVICE_PATH
# and A3_DTB_NAMES first; the three devices differ only in their device trees.
COMMON_PATH := device/samsung/a3/common

ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Architecture (same as the LineageOS 19.1 tree: 32-bit userspace, 64-bit binder)
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53
TARGET_USES_64_BIT_BINDER := true

# Platform
TARGET_BOARD_PLATFORM := msm8916
TARGET_BOOTLOADER_BOARD_NAME := MSM8916
TARGET_NO_BOOTLOADER := true

# Kernel: built from the LineageOS 19.1 sources (kernel/samsung/msm8916), the
# same way as there: GCC 4.9, one defconfig for all A300 variants
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := console=null androidboot.hardware=qcom user_debug=23 msm_rtb.filter=0x3F ehci-hcd.park=3 androidboot.bootdevice=7824900.sdhci androidboot.selinux=permissive
BOARD_KERNEL_IMAGE_NAME := zImage
TARGET_KERNEL_SOURCE := kernel/samsung/msm8916
TARGET_KERNEL_CONFIG := lineageos_a3_defconfig
TARGET_KERNEL_CLANG_COMPILE := false
# DTB_NAMES makes the kernel build this variant's device trees only
TARGET_KERNEL_ADDITIONAL_FLAGS := HOSTCFLAGS="-fuse-ld=lld -Wno-unused-command-line-argument"  DTB_NAMES="$(A3_DTB_NAMES)"
# dt.img (QCDT) is packed by Android.mk from $(A3_DTB_NAMES) only.
# AOSP mkbootimg cannot write a QCDT section; this is LineageOS' copy with --dt
BOARD_CUSTOM_MKBOOTIMG := $(COMMON_PATH)/mkbootimg
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset 0x02000000 --tags_offset 0x01E00000 --dt $(OUT_DIR)/target/product/$(notdir $(DEVICE_PATH))/dt.img
# The kernel has CONFIG_RD_XZ and CONFIG_RD_GZIP only (no LZMA / LZ4)
BOARD_RAMDISK_USE_XZ := true

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 13631488
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 15728640
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1568669696
BOARD_USERDATAIMAGE_PARTITION_SIZE := 10537124096
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_HAS_LARGE_FILESYSTEM := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
# The device has no vendor partition, but the recovery ramdisk needs a real
# /vendor directory (system/vendor would make it a symlink and break rsync)
TARGET_COPY_OUT_VENDOR := vendor

# Recovery
TARGET_RECOVERY_DEVICE_DIRS += $(COMMON_PATH)
TARGET_RECOVERY_FSTAB := $(COMMON_PATH)/recovery/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
TARGET_RECOVERY_QCOM_RTC_FIX := true
BOARD_HAS_NO_SELECT_BUTTON := true
BOARD_SUPPRESS_SECURE_ERASE := true
RECOVERY_SDCARD_ON_DATA := true

# TWRP
TW_THEME := portrait_hdpi
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 255
# The panel runs at 60 Hz; TWRP defaults to redrawing at 30 fps
TW_FRAMERATE := 60
# No health HAL is running in this recovery; read the battery from sysfs
TW_USE_LEGACY_BATTERY_SERVICES := true
TW_DEFAULT_BRIGHTNESS := 162
TW_HAS_DOWNLOAD_MODE := true
TW_NO_REBOOT_BOOTLOADER := true
TW_NO_USB_STORAGE := true
TW_INPUT_BLACKLIST := "accelerometer_sensor"
TW_INCLUDE_NTFS_3G := true
TW_USE_TOOLBOX := true
TW_EXCLUDE_APEX := true
TW_EXCLUDE_TWRPAPP := true
TW_DEFAULT_LANGUAGE := en

# Size: the recovery partition is 15 MiB (prepare_ramdisk.sh trims further)
TW_EXCLUDE_NANO := true
TW_EXCLUDE_BASH := true
TW_EXCLUDE_TZDATA := true
TW_EXCLUDE_LPDUMP := true
# "=" not ":=": TARGET_RECOVERY_ROOT_OUT is not defined yet at this point
BOARD_RECOVERY_IMAGE_PREPARE = $(BASH) $(COMMON_PATH)/prepare_ramdisk.sh $(TARGET_RECOVERY_ROOT_OUT)
