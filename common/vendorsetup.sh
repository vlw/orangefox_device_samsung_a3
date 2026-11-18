# OrangeFox build variables for a3lte / a3ulte / a33g.
# Usage: export FOX_BUILD_DEVICE=a3lte; . build/envsetup.sh; lunch twrp_a3lte-eng
case "$FOX_BUILD_DEVICE" in
a3lte|a3ulte|a33g)
	export TARGET_ARCH=arm
	export FOX_SAMSUNG_DEVICE=1
	export FOX_USE_SAMSUNG_SPECIAL=1   # append SEANDROIDENFORCE
	export FOX_TARGET_DEVICES="$FOX_BUILD_DEVICE,${FOX_BUILD_DEVICE}xx"
	export FOX_RECOVERY_INSTALL_PARTITION="/dev/block/bootdevice/by-name/recovery"
	export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/bootdevice/by-name/system"
	export FOX_RECOVERY_BOOT_PARTITION="/dev/block/bootdevice/by-name/boot"
	# the recovery partition is only 15 MiB
	export FOX_REMOVE_AAPT=1
	export FOX_DELETE_AROMAFM=1
	# full tool set: bash, InfoZip zip (default) and OrangeFox's own nano
	export FOX_USE_BASH_SHELL=1
	export FOX_USE_NANO_EDITOR=1
	# No UPX: every start of a packed binary costs ~130 ms of unpacking, and the
	# xz-compressed ramdisk ends up ~700 KiB smaller with plain binaries
	export FOX_COMPRESS_EXECUTABLES=0
	;;
esac
