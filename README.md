# iOS 27.2 (`24B119`) + On-Phone Dual-Boot for Xiaomi 11 Lite 5G NE (`lisa`)

Complete board support, kernel/driver patches, userland fixes, and standalone on-phone U-Boot Dual-Boot Picker (iOS 27.2 + LineageOS 24.0 Android 17) for the **Xiaomi 11 Lite 5G NE** (`lisa`, Snapdragon 778G / SM7325).

> **Note:** This repository contains only open-source patches, device trees, U-Boot board profiles, and build instructions. It contains **no** Apple IPSW/APFS images, **no** proprietary Qualcomm/Xiaomi vendor firmware blobs, and **no** private keys.

## What Works on iOS 27.2 (`24B119`)

- **Display & Performance:** 1080×2400 AMOLED @ **90 Hz / 60 Hz live switching** via *Settings → Accessibility → Motion → Limit Frame Rate* (`hw.display.hz` + panel DCS `0x2f`), `fb_scanout=1` direct IOSurface scanout, `fb_yuv=1` Safari video compositing, full Metal (`ArcturusEngine`) with 353 precompiled shaders cached on UFS (~86 FPS).
- **Punch-Hole Status Bar:** Dynamic Island disabled (`island=0`) with left punch-hole clearance (`statusbar-leading-shift = <28>`).
- **Persistent UFS Storage:** Full uncompressed `--metal` + `sapd` system image on `win` (~16.1 GiB) + **38.2 GiB writable persistent `/private/var` APFS** (`write-first = <4718592>` in `board.dts` with hardware `ufshc` write-window enforcement).
- **Apple Services & Apps:** App Store / AMS / iCloud sign-in fixes (`inject_store.c` reentrancy guard, `inject_mad.c` CFString type guard, updated regional Apple/Fastly `/etc/hosts`), Weather, Calendar, Settings, Safari, Dropbear SSH.
- **Drivers & Bring-Up:** Goodix touch (`480 Hz`), AW8697 haptics, backlight, Wi-Fi, Bluetooth, battery/charger, buttons, ADSP/MPSS (`/private/var/fw/` fallback), TFA9873N1B speaker driver fixes, camera sensor support.
- **Standalone On-Phone Dual-Boot Picker (No PC Required):**
  - Boots on every power-on or reboot from either OS using **Volume Up / Volume Down** + **Power** (`stdin=serial,button-kbd`).
  - **iOS 27.2 (HakiOS):** Boots standalone directly from `boot_b` with `flashboot.apfs` embedded inside the `XNUP` payload (`resident=`).
  - **Android (LineageOS 24.0 / Android 17 + Magisk + microG):** Chainloads the Magisk-patched Android `boot` image stored in `boot_a` + `vendor_boot_b` via `hakios android` (`booti`, preserving ABL's DTBO-applied FDT, `os_version`, and Keymaster/wrappedkey handoff).
  - **HakiOS USB Recovery (`xnuloader`):** Clears `0xF0000000` payload magic (`hakios clear`) and drops into `xnuloader` USB fastboot mode for kernel/driver development.

## Repository Layout

```
├── board/dts/lisa/               # HakiOS XNU board & SoC device trees (storage LBA window, punch-hole shift)
├── uefi/platform/xiaomi/lisa/    # U-Boot board profile, defconfig, DTS, and dual-boot menu (hakios.env)
├── patches/
│   ├── hakios-xnu-kernel-lisa.patch   # All 22 kernel/driver/userland/Apple-ID/framebuffer changes
│   └── hakios-uefi-dualboot.patch     # U-Boot v3 HKUB scanner, `hakios android` (booti), `hakios clear`, pack.py --v3/--os-version
├── dts-reference/                # Reference downstream SM7325 / lisa Linux DTS files
└── scripts/
    └── build-dualboot.sh         # Helper to pack standalone XNUP payload & dual-boot v3 boot image
```

## Upstream Base Commits

- `oosexgang/hakios-xnu-kernel` @ `af2c289` (`common`)
- `oosexgang/hakios-uefi` @ `93e98ee` (`main`)

## How to Apply & Build

### 1. Apply patches and board files

```bash
# In hakios-xnu-kernel (at af2c289):
git -C hakios-xnu-kernel apply /path/to/ios-lisa/patches/hakios-xnu-kernel-lisa.patch
cp -a /path/to/ios-lisa/board/dts/lisa hakios-xnu-kernel/arch/arm64/boot/dts/lisa

# In hakios-uefi (at 93e98ee):
git -C hakios-uefi apply /path/to/ios-lisa/patches/hakios-uefi-dualboot.patch
mkdir -p hakios-uefi/platform/xiaomi
cp -a /path/to/ios-lisa/uefi/platform/xiaomi/lisa hakios-uefi/platform/xiaomi/lisa
```

### 2. Build U-Boot Dual-Boot Picker

```bash
cd hakios-uefi
U_BOOT_OUT=$PWD/build/u-boot-lisa-dualboot CROSS_COMPILE=aarch64-linux-gnu- ./u-boot/build.sh xiaomi/lisa
```

### 3. Pack Standalone iOS 27.2 Payload & Dual-Boot Image

Build `root26-darwin.apfs` with `--slack 64` so `kernel + root26-darwin-compact.apfs + resident=flashboot.apfs` fits under the 63 MiB `PAYLOAD_LIMIT`, then run [`scripts/build-dualboot.sh`](scripts/build-dualboot.sh).

> **Important for Android chainloading:** Pass `--os-version` matching your Android `boot.img` header (e.g. `0x220001ac` for LineageOS 24.0 / Android 17 `2026-12`) so Qualcomm ABL passes the matching OS patch level to TrustZone/Keymaster for `/data` wrappedkey decryption.

### 4. Daily-Driver iOS 27.2 Boot Cmdline

```text
cpus=8 bootcpu=7 cpufreq=1 gov_hint_pct=95 ddr=2 l3=1 llcc=2 thermal=2 th_trip=900 th_clear=840
battery=1 buttons=1 backlight=2 panel_refresh=36 fb_hz=90 fb_scanout=1 fb_yuv=1
touchscreen=1 touch_rate=480 touch_poll_us=2000 gpu=1 metal=1 metal_luma_boost=1 gpu_fair_ms=8
atm_diagnostic_config=0x20000000 arcturus_hud=auto island=0 poster_collections=1 metal_not=PosterBoard
root_apfs=ufs_win ufs=2 ufs_native=1 ufs_write=1 var_apfs=1
adsp=1 battmgr=2 adsp_keep_rails=1 adsp_ready_ms=300 sound=4 sound_below=160 tfa_nolock_ok=1 tfa_keep_52=1
sensors=1 cam=5 mic=3 haptic=5 torch=3 wifi=1 wifi_mac=02:11:22:33:44:55 bt=2 modem=1
launchd_unsecure_cache=1 loader_return_after=0
```

### 5. Dual-Boot Partition Layout (128 GB UFS)

- **Active Android slot (`_b`):**
  - `boot_b` → `hakios-lisa-dualboot-v3.img` (U-Boot Dual-Boot Picker + embedded iOS 27.2 standalone payload)
  - `boot_a` → Magisk-patched LineageOS 24.0 `boot.img` (chainloaded by `hakios android boot_a vendor_boot_b`)
  - `vendor_boot_b`, `dtbo_b`, `vbmeta_b`, `super`, `userdata` (~64 GB) → LineageOS 24.0 (Android 17)
- **iOS partition:**
  - `win` (~60.4 GB, LBA `15869184..30617343`) → iOS 27.2 system APFS (`0..18 GiB`) + persistent `/private/var` APFS (`18..56.26 GiB`)
