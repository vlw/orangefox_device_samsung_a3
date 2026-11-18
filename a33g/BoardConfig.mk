# SM-A300H: differs from the other A300 variants only in A3_DTB_NAMES
DEVICE_PATH := device/samsung/a3/a33g
A3_DTB_NAMES := msm8916-sec-a33g-eur-r00 msm8916-sec-a33g-eur-r01 msm8916-sec-a33g-eur-r03 msm8916-sec-a33g-eur-r04
include device/samsung/a3/common/BoardConfigCommon.mk
TARGET_OTA_ASSERT_DEVICE := a33g,a33gxx
