#!/bin/bash
# Runs on the finished recovery ramdisk (BOARD_RECOVERY_IMAGE_PREPARE), after
# OrangeFox's own processing and before it is packed. $1 = recovery/root
set -e
R=$1

# Nothing in the ramdisk links against ICU and bionic's own "libicu.so" is not
# shipped at all, so these three libraries (3.3 MiB) are dead weight
rm -f "$R"/system/lib/{libandroidicu,libicui18n,libicuuc}.so
# Nothing links against these either
rm -f "$R"/system/lib/{libclang_rt.ubsan_standalone-arm-android,android.frameworks.stats@1.0}.so
# Theme font no page or resource refers to (393 KiB)
rm -f "$R"/twres/fonts/Chococooky.ttf
# The full ncurses terminfo database (3 MiB) comes with bash; nano brings the
# few entries a recovery terminal or adb shell actually uses
if [ -d "$R/FFiles/nano/terminfo" ] && [ ! -L "$R/system/etc/terminfo" ]; then
	rm -rf "$R/system/etc/terminfo"
	ln -s /FFiles/nano/terminfo "$R/system/etc/terminfo"
fi

# Lock screen swipe: the theme puts its start zone at screen bottom - 48 with a
# height of 144, so only the last 24 px of this 540x960 panel are inside it,
# and the lock page draws no gesture line to aim at. Move the zone fully on
# screen (bottom 72 px) and show the same line the other pages show.
V="$R/twres/resources/vars.xml"
P="$R/twres/pages/anywhere.xml"
[ -f "$V" ] && [ -f "$P" ] || { echo "prepare_ramdisk: theme files missing in $R" >&2; exit 1; }
# Incremental builds may hand us an already patched ramdisk
sed -i 's|"unlock_gest_y" value="%screen_original_h%-48"|"unlock_gest_y" value="%screen_original_h%-144"|' "$V"
grep -q '"unlock_gest_y" value="%screen_original_h%-144"' "$V"
grep -A1 '<page name="lock">' "$P" | grep -q gestures_line ||
	sed -i 's|<page name="lock">|&\n\t\t\t<template name="gestures_line"/>|' "$P"
grep -A1 '<page name="lock">' "$P" | grep -q gestures_line

# Clock in the middle of the status bar by default (theme: 0 right, 1 center,
# 2 left); OrangeFox has no build flag for it
sed -i 's|"center_clock" value="2"|"center_clock" value="1"|' "$V"
grep -q '"center_clock" value="1"' "$V"
