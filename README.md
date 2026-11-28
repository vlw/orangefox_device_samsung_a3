<div align="center">

# 🦊 OrangeFox Recovery for the Galaxy A3 (2015)

**One device tree, three phones: SM-A300F · SM-A300FU · SM-A300H**

![OrangeFox](https://img.shields.io/badge/OrangeFox-R12.0-orange?style=flat-square)
![Manifest](https://img.shields.io/badge/manifest-fox__12.1-blue?style=flat-square)
![SoC](https://img.shields.io/badge/SoC-MSM8916-lightgrey?style=flat-square)
![Kernel](https://img.shields.io/badge/kernel-3.10%20(LineageOS%2019.1)-green?style=flat-square)
![Size](https://img.shields.io/badge/recovery-%E2%89%A4%2015%20MiB-yellow?style=flat-square)

</div>

---

A complete, unofficial OrangeFox build for the 2015 Galaxy A3. The kernel is built
from source, the three variants share everything except their device tree blobs,
and one script turns a freshly synced OrangeFox tree into flashable images for all
of them.

## Contents

- [Devices](#devices)
- [What works](#what-works)
- [Building](#building)
- [Flashing](#flashing)
- [What this tree changes](#what-this-tree-changes)
- [Fitting into 15 MiB](#fitting-into-15-mib)
- [Repository layout](#repository-layout)
- [Known limitations](#known-limitations)
- [Credits](#credits)

## Devices

| Codename | Model | Network | Device tree blobs (QCDT) |
| :-- | :-- | :-- | :-- |
| `a3lte` | SM-A300F | LTE | `msm8916-sec-a3-eur-r00`, `-r01` |
| `a3ulte` | SM-A300FU | LTE | `msm8916-sec-a3u-eur-r01` |
| `a33g` | SM-A300H | 3G | `msm8916-sec-a33g-eur-r00`, `-r01`, `-r03`, `-r04` |

The kernel, its configuration and the ramdisk are identical for all three. Each
variant gets a `dt.img` packed from its own hardware revisions only, byte for byte
the same as the one the LineageOS 19.1 build ships.

## What works

- ✅ Display, touch screen, brightness control
- ✅ Swipe-up lock screen, gesture navigation, console (swipe down from the top)
- ✅ adb (root), MTP, battery level and charging state
- ✅ Flashlight (RT5033 flash LED)
- ✅ Vibration with short, crisp defaults (buttons 3 ms, keyboard 6 ms, actions 15 ms)
- ✅ Terminal with **bash**, **zip** and **nano**
- ✅ Odin flashable `.tar` and installable `.zip` produced on every build
- ✅ Defaults: UTC+3, clock centred in the status bar, 60 fps UI

> [!NOTE]
> Tested on an SM-A300F (`a3lte`). `a3ulte` and `a33g` differ from it only in
> their device tree blobs and build the same way, but have not been run on
> hardware yet.

## Building

### 1. Sync OrangeFox 12.1

```bash
git clone https://gitlab.com/OrangeFox/sync.git ~/OrangeFox_sync
cd ~/OrangeFox_sync
./orangefox_sync.sh --branch 12.1 --path ~/fox_12.1
```

> [!TIP]
> The sync script runs `repo sync` with one job per CPU core. On a big machine
> Google's AOSP servers answer that with `HTTP 429` / `RESOURCE_EXHAUSTED`.
> Limit it to four jobs and run the script again; it resumes where it stopped:
>
> ```bash
> sed -i 's/-j\$(nproc --all)/-j4/' orangefox_sync.sh
> ```

### 2. Add this tree

```bash
cd ~/fox_12.1
git clone https://github.com/vlw/orangefox_device_samsung_a3.git device/samsung/a3
```

### 3. Build

```bash
device/samsung/a3/build.sh            # all three devices
device/samsung/a3/build.sh a3lte      # or only the ones you need
```

The script

1. clones the kernel into `kernel/samsung/msm8916` if it is not there yet,
2. applies the patches from [`patches/`](patches) to the OrangeFox sources
   (patches that are already in place are skipped, so it is safe to run again,
   also after a `repo sync`),
3. builds every device from a clean recovery root,
4. collects the images, the Odin archives and `SHA256SUMS` in `release/`.

```
==> Building a3lte (log: device/samsung/a3/release/build_a3lte.log)
==> a3lte: 14258 KiB, 1101 KiB left in the recovery partition
==> Building a3ulte (log: device/samsung/a3/release/build_a3ulte.log)
==> a3ulte: 14088 KiB, 1271 KiB left in the recovery partition
==> Building a33g (log: device/samsung/a3/release/build_a33g.log)
==> a33g: 14600 KiB, 759 KiB left in the recovery partition
==> Done: device/samsung/a3/release
```

<details>
<summary>Building by hand instead</summary>

```bash
cd ~/fox_12.1
git clone -b lineage-19.1 https://github.com/vlw/android_kernel_samsung_msm8916-caf.git kernel/samsung/msm8916
git -C bootable/recovery apply ../../device/samsung/a3/patches/bootable/recovery/*.patch
git -C packages/modules/adb apply ../../../device/samsung/a3/patches/packages/modules/adb/*.patch

export FOX_BUILD_DEVICE=a3lte ALLOW_MISSING_DEPENDENCIES=true LC_ALL=C
source build/envsetup.sh
lunch twrp_a3lte-eng
rm -rf out/target/product/a3lte/recovery out/target/product/a3lte/root
mka adbd recoveryimage
```

Removing `recovery/` and `root/` before a rebuild matters: the build system does
not copy libraries rebuilt from changed sources into an existing recovery root
again.

</details>

## Flashing

| Tool | File | How |
| :-- | :-- | :-- |
| Odin | `OrangeFox-…-<device>.img.tar` | Download mode, file in **AP**, *Auto Reboot* off |
| heimdall | `OrangeFox-…-<device>.img` | `heimdall flash --RECOVERY OrangeFox-…-<device>.img` |
| A running recovery | `OrangeFox-…-<device>.img` | Flash image → *Recovery*, or `dd` it to `/dev/block/bootdevice/by-name/recovery` |

*Download mode:* power off, hold **Volume Down + Home + Power**, confirm with
**Volume Up**. *Recovery:* hold **Volume Up + Home + Power**.

## What this tree changes

### Kernel

Source: **[vlw/android_kernel_samsung_msm8916-caf](https://github.com/vlw/android_kernel_samsung_msm8916-caf)**,
branch `lineage-19.1`, the same kernel the LineageOS 19.1 build for these phones
uses. It is built in tree with GCC 4.9 from `lineageos_a3_defconfig`, with
[`common/recovery.config`](common/recovery.config) merged on top for the recovery.

That branch also carries a fix this recovery depends on:
**`f2fs: Refuse to mount filesystems with unknown feature bits`**. The 3.10 f2fs
driver used to mount a `/data` formatted by a modern `mkfs.f2fs`
(`extra_attr`, `inode_checksum`, `compression`, …), misread every inode and
panic on the first write, corrupting the filesystem on the way. Now such a
partition is simply left alone.

### OrangeFox sources — [`patches/`](patches)

| Project | Patch | Why |
| :-- | :-- | :-- |
| `bootable/recovery` | `gui: gesture: Compare the screen center in screen pixels` | Swipe-up gestures compared pixel coordinates with a theme-unit value and could never fire on a screen smaller than the 1080×1920 theme — the lock screen could not be unlocked. |
| `bootable/recovery` | `mtp: ffs: Don't open the legacy MTP device twice` | `/dev/mtp_usb` was opened twice; the 3.10 `f_mtp` driver allows one opener, so MTP never started. |
| `bootable/recovery` | `usb: Set distinct PIDs and sys.usb.state for legacy android_usb` | `init.recovery.usb.rc` reused `18D1:D001` for `mtp,adb` (breaking MTP on Windows) and never set `sys.usb.state`, so exiting or cancelling ADB sideload hung forever waiting on `sys.usb.state`. |
| `bootable/recovery` | `gui: Wake the screen on physical HOME (KEY_HOMEPAGE) press` | The physical Home button reports `KEY_HOMEPAGE` (172) and did not wake a blanked display. |
| `bootable/recovery` | `partitionmanager: Reap the MTP child before clearing mtppid` | `Disable_MTP()` cleared `mtppid` before `waitpid()`, leaving a zombie recovery process behind. |
| `packages/modules/adb` | `adb: Bring back support for legacy FunctionFS` | From LineageOS. The 3.10 kernel's FunctionFS has no AIO; without this adbd stays `offline`. |

### Device tree

- **Boot image:** Samsung layout with a QCDT `dt.img`, built with LineageOS'
  `mkbootimg` (AOSP's cannot write the `--dt` section) and signed off with
  `SEANDROIDENFORCE`.
- **Kernel build:** `xz` from LineageOS' prebuilts, because the kernel image is
  `CONFIG_KERNEL_XZ` and AOSP's `xz` lacks the ARM BCJ filter.
- **USB:** FunctionFS AIO compatibility set in `on init`, before adbd starts.
- **Battery:** read straight from sysfs, there is no health HAL in the recovery.
- **Flashlight:** OrangeFox expects `<dir>/brightness`; Samsung names the node
  `/sys/class/camera/flash/rear_flash`, so init links one to the other.
- **Lock screen:** the theme's swipe zone was mostly below the screen edge on a
  540×960 panel; it is moved fully on screen and the gesture line is drawn.

## Fitting into 15 MiB

The recovery partition is 15 MiB. A straightforward build was 18.5 MiB.

| | Before | After |
| :-- | --: | --: |
| Kernel (`zImage`, xz) | 6.4 MiB | 4.0 MiB |
| Ramdisk (xz) | 11.7 MiB | 9.6 MiB |
| **Image** | **18.5 MiB** | **13.8 – 14.3 MiB** |

**Kernel** — [`common/recovery.config`](common/recovery.config) drops what a
recovery never touches: Wi-Fi, Bluetooth, NFC, FM radio, video codecs and JPEG,
the audio codecs, netfilter, PPP/TUN, IPv6, tracing and the symbol table. The
camera core stays because the flash LED driver lives under it.

**Ramdisk** — [`common/prepare_ramdisk.sh`](common/prepare_ramdisk.sh) runs on
the finished ramdisk and removes

- the three ICU libraries (3.3 MiB) and two more libraries nothing links against,
- an unused theme font (384 KiB),
- the full terminfo database (3 MiB), replaced by the few entries nano ships.

Also dropped: `aapt`, AromaFM, tzdata, lpdump.

**No UPX.** OrangeFox can pack executables with UPX. Inside an xz-compressed
ramdisk that makes the image *bigger* (by about 1 MiB here) and costs ~130 ms of
unpacking on every start of a program. It is switched off.

All 28 languages, all theme fonts and the full tool set stay.

## Repository layout

```
device/samsung/a3
├── build.sh                    one-shot build of all variants
├── common/
│   ├── BoardConfigCommon.mk    board, kernel, partitions, TWRP flags
│   ├── a3.mk                   product and OrangeFox defaults
│   ├── vendorsetup.sh          FOX_* build variables
│   ├── Android.mk              per-variant dt.img, kernel config merge
│   ├── recovery.config         kernel config fragment for the recovery
│   ├── prepare_ramdisk.sh      ramdisk trimming and theme defaults
│   ├── mkbootimg               mkbootimg with QCDT support (LineageOS)
│   ├── tools/xz                xz with ARM BCJ (LineageOS prebuilts)
│   └── recovery/               fstab, twrp.flags, init.recovery.qcom.rc
├── a3lte/  a3ulte/  a33g/      product + DTB list per variant
└── patches/                    patches to the OrangeFox sources
```

## Known limitations

- **No decryption of an encrypted `/data`.** The QSEE keymaster stack does not
  fit next to everything else; unencrypted data works.
- **`/data` from a newer kernel is not mounted.** A `/data` formatted by a modern
  kernel or `mkfs.f2fs` uses on-disk features the 3.10 driver does not
  understand. It is refused on purpose (see the kernel fix above); format it from
  the recovery to use it.
- **Little headroom.** 0.7 – 1.2 MiB are left in the partition. Larger additions
  need something else to go first.
- Panic traces in `pstore` show addresses only (no `KALLSYMS`); resolve them with
  `out/target/product/<device>/obj/KERNEL_OBJ/System.map`.

## Credits

- [OrangeFox Recovery Project](https://gitlab.com/OrangeFox) and [TeamWin](https://github.com/TeamWin) for the recovery itself
- [LineageOS](https://github.com/LineageOS) for `mkbootimg`, the `xz` prebuilt and the legacy FunctionFS adbd patch (Arne Coucheron)
- OrangeFox's official MSM8916 Samsung trees (`j5-common`, `j5lte`, …) as the starting point for the layout
