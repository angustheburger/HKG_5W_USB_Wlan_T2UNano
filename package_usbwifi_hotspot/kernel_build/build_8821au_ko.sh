#!/bin/sh
# Rebuilds modules/8821au.ko for TP-Link Archer T2U Nano (2357:011e, RTL8811AU/8821AU)
# Target: HKG Gen5W / Telechips TCC803x (Linux 3.18.24-tcc SMP preempt mod_unload ARMv7 p2v8)
# Requires: gcc-9-arm-linux-gnueabi, binutils-arm-linux-gnueabi, bc, bison, flex, libssl-dev, lzop, patch, curl, tar
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$SCRIPT_DIR/../modules"
PATCH_FILE="$SCRIPT_DIR/8821au-t2u-driver-changes.patch"
WORK_DIR="${WORK_DIR:-/tmp/build_8821au_t2u}"

KERNEL_COMMIT="3402d473aed6a2b82c5d08e0ceafc4a54701a4a0"   # C457/android_kernel_telechips_tcc897x
DRIVER_COMMIT="1a819991f5b75e64dfcf922b96a6681f367cbba0"   # morrownr/8821au-20210708
GEIJOH_REPO="https://github.com/Geijoh/hmgapi-usb-wifi.git"

mkdir -p "$WORK_DIR/bin" "$WORK_DIR/kernel" "$WORK_DIR/8821au" "$OUT_DIR"
ln -sf "$(which arm-linux-gnueabi-gcc-9)" "$WORK_DIR/bin/arm-linux-gnueabi-gcc"
export PATH="$WORK_DIR/bin:$PATH"
export ARCH=arm
export CROSS_COMPILE=arm-linux-gnueabi-

if [ ! -f "$WORK_DIR/kernel/Makefile" ]; then
    curl -sSL "https://codeload.github.com/C457/android_kernel_telechips_tcc897x/tar.gz/$KERNEL_COMMIT" \
        | tar xz --strip-components=1 -C "$WORK_DIR/kernel"
fi

if [ ! -f "$WORK_DIR/8821au/Makefile" ]; then
    curl -sSL "https://codeload.github.com/morrownr/8821au-20210708/tar.gz/$DRIVER_COMMIT" \
        | tar xz --strip-components=1 -C "$WORK_DIR/8821au"
fi

if [ ! -d "$WORK_DIR/hmgapi-usb-wifi" ]; then
    git clone --depth=1 "$GEIJOH_REPO" "$WORK_DIR/hmgapi-usb-wifi"
fi

cd "$WORK_DIR/kernel"
cp include/linux/compiler-gcc5.h include/linux/compiler-gcc9.h
touch .scmversion
. "$WORK_DIR/hmgapi-usb-wifi/usb-wifi/tools/sg2ev/prep.sh"
cp "$WORK_DIR/hmgapi-usb-wifi/usb-wifi/tools/sg2ev/kernel.config" .config
yes "" | make olddefconfig >/dev/null 2>&1 || make olddefconfig >/dev/null 2>&1
make -j"$(nproc)" modules_prepare

cd "$WORK_DIR/8821au"
if ! patch -p1 --dry-run -R < "$PATCH_FILE" >/dev/null 2>&1; then
    patch -p1 < "$PATCH_FILE"
fi
make -j"$(nproc)" \
    KSRC="$WORK_DIR/kernel" \
    CONFIG_PLATFORM_AUTODETECT=n \
    CONFIG_RTW_ANDROID=4 \
    CONFIG_LOAD_PHY_PARA_FROM_FILE=n \
    CONFIG_POWER_SAVING=n \
    CONFIG_WIFI_MONITOR=n \
    CONFIG_RTW_LOG_LEVEL=2 \
    EXTRA_LDFLAGS= \
    KCFLAGS="-DCONFIG_RTW_REGD_SRC=0 -DCONFIG_APPEND_VENDOR_IE_ENABLE -DCONFIG_LITTLE_ENDIAN -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT" \
    modules

arm-linux-gnueabi-strip --strip-debug -o "$OUT_DIR/8821au.ko" "$WORK_DIR/8821au/8821au.ko"
echo "Built $OUT_DIR/8821au.ko (unstripped copy kept at $WORK_DIR/8821au/8821au.ko)"
