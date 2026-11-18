ifneq ($(filter a3lte a3ulte a33g,$(TARGET_DEVICE)),)

# QCDT image with exactly this variant's hardware revisions; a stale DTB of
# another model left in KERNEL_OBJ must never be scanned by dtbTool.
A3_DT_IMAGE := $(PRODUCT_OUT)/dt.img
A3_DT_STAGE := $(PRODUCT_OUT)/obj/a3_dtbs
A3_KERNEL_OBJ := $(PRODUCT_OUT)/obj/KERNEL_OBJ

$(A3_DT_IMAGE): $(PRODUCT_OUT)/kernel
	rm -rf $(A3_DT_STAGE) && mkdir -p $(A3_DT_STAGE)
	cp $(addprefix $(A3_KERNEL_OBJ)/arch/arm/boot/dts/,$(addsuffix .dtb,$(A3_DTB_NAMES))) $(A3_DT_STAGE)/
	vendor/recovery/tools/dtbToolCM -2 -s $(BOARD_KERNEL_PAGESIZE) -p $(A3_KERNEL_OBJ)/scripts/dtc/ -o $@ $(A3_DT_STAGE)/

$(PRODUCT_OUT)/recovery.img: $(A3_DT_IMAGE)

# The kernel is CONFIG_KERNEL_XZ, which needs xz's ARM BCJ filter. The xz in
# AOSP's prebuilts/build-tools lacks it; tools/xz is LineageOS' fixed prebuilt.
TOOLS_PATH_OVERRIDE += PATH=$(BUILD_TOP)/device/samsung/a3/common/tools:$$PATH

# Merge recovery.config over the defconfig. kernel.mk only accepts fragments
# that live inside the kernel tree, so the defconfig is named again as the
# first "fragment" and ours follows by absolute path.
KERNEL_ADDITIONAL_CONFIG := $(TARGET_KERNEL_CONFIG) $(BUILD_TOP)/device/samsung/a3/common/recovery.config
$(PRODUCT_OUT)/obj/KERNEL_OBJ/.config: device/samsung/a3/common/recovery.config

endif
