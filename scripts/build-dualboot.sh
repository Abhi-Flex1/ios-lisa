#!/usr/bin/env bash
# Pack standalone iOS 27.2 XNUP payload and v3 U-Boot Dual-Boot Picker image for Xiaomi 11 Lite 5G NE (lisa).
set -euo pipefail

KERNEL="${KERNEL:-xnu-12377-hakios/BUILD/obj/mach.development.bcm2837}"
ROOT_TREE="${ROOT_TREE:-ios27/root26-darwin-tree}"
FLASHBOOT="${FLASHBOOT:-ios27/flashboot.apfs}"
UBOOT_BIN="${UBOOT_BIN:-hakios-uefi/build/u-boot-lisa-dualboot/u-boot.bin}"
LOADER_EFI="${LOADER_EFI:-hakios-xnu-kernel/arch/arm64/boot/loader.efi}"
OS_VERSION="${OS_VERSION:-0x220001ac}"
OUT_IMG="${OUT_IMG:-hakios-uefi/build/hakios-lisa-dualboot-v3.img}"

CMDLINE="cpus=8 bootcpu=7 cpufreq=1 gov_hint_pct=95 ddr=2 l3=1 llcc=2 thermal=2 th_trip=900 th_clear=840 battery=1 buttons=1 backlight=2 panel_refresh=36 fb_hz=90 fb_scanout=1 fb_yuv=1 touchscreen=1 touch_rate=480 touch_poll_us=2000 gpu=1 metal=1 metal_luma_boost=1 gpu_fair_ms=8 atm_diagnostic_config=0x20000000 arcturus_hud=auto island=0 poster_collections=1 metal_not=PosterBoard root_apfs=ufs_win ufs=2 ufs_native=1 ufs_write=1 var_apfs=1 adsp=1 battmgr=2 adsp_keep_rails=1 adsp_ready_ms=300 sound=4 sound_below=160 tfa_nolock_ok=1 tfa_keep_52=1 sensors=1 cam=5 mic=3 haptic=5 torch=3 wifi=1 wifi_mac=02:11:22:33:44:55 bt=2 modem=1 launchd_unsecure_cache=1 loader_return_after=0 epoch=$(date +%s)"

python3 hakios-xnu-kernel/tools/apfs/mkapfs.py -z --plain fw --slack 64 \
  -o ios27/root26-darwin-compact.apfs hakios="$ROOT_TREE"

python3 hakios-xnu-kernel/arch/arm64/boot/mkpayload.py \
  -o ios27/run-lisa-standalone.payload \
  kernel="$KERNEL" \
  ramdisk=ios27/root26-darwin-compact.apfs \
  resident="$FLASHBOOT" \
  --cmdline "$CMDLINE"

python3 hakios-uefi/u-boot/pack.py --v3 --os-version "$OS_VERSION" \
  --u-boot "$UBOOT_BIN" \
  --loader "$LOADER_EFI" \
  --payload ios27/run-lisa-standalone.payload \
  -o "$OUT_IMG"
