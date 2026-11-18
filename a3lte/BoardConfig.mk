# SM-A300F: differs from the other A300 variants only in A3_DTB_NAMES
DEVICE_PATH := device/samsung/a3/a3lte
A3_DTB_NAMES := msm8916-sec-a3-eur-r00 msm8916-sec-a3-eur-r01
include device/samsung/a3/common/BoardConfigCommon.mk
TARGET_OTA_ASSERT_DEVICE := a3lte,a3ltexx
