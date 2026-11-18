# Product configuration shared by a3lte / a3ulte / a33g
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
BOARD_VENDOR := samsung

# OrangeFox
OF_MAINTAINER := vlw
OF_USE_GREEN_LED := 0
OF_FLASHLIGHT_ENABLE := 1
# init.recovery.qcom.rc links this to Samsung's /sys/class/camera/flash/rear_flash
OF_FL_PATH1 := /dev/a3_torch
# Plain POSIX zone: the theme's own UTC+3 entry ("SAUST-3;SAUDT") ends up as UTC+4
# because daylight saving is on by default
OF_DEFAULT_TIMEZONE := MSK-3
# button, keyboard, action
OF_VIBRATION_DEFAULTS := 3,6,15
OF_DONT_PATCH_ENCRYPTED_DEVICE := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_DISABLE_MIUI_SPECIFIC_FEATURES := 1
OF_QUICK_BACKUP_LIST := /boot;/data;/system_image;
