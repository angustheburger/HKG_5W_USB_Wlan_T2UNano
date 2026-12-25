# HKG_5W_USB_Wlan (TP-Link Archer T2U Nano Fork)

Fork of [`GRT47/HKG_5W_USB_Wlan`](https://github.com/GRT47/HKG_5W_USB_Wlan) (`v2.0.12`, commit `2064d56`) adapted for:

- **Target:** 2023 Hyundai Elantra N (Canada), CN7N23 CAN, Gen5W / Telechips `tcc803x`, Android 4.4.2, kernel `3.18.24-tcc SMP preempt mod_unload ARMv7 p2v8`, running NEMESIS
- **Adapter:** TP-Link Archer T2U Nano (`2357:011e`, Realtek RTL8811AU/8821AU)

## Changes vs. Upstream GRT47

1. **Driver (`package_usbwifi_hotspot/kernel_build/`):**
   - `8821au-t2u-driver-changes.patch` against `morrownr/8821au-20210708` @ `1a819991f5b75e64dfcf922b96a6681f367cbba0`:
     - `os_dep/linux/os_intfs.c`: `strscpy` -> `strlcpy`; default interface names `rtwlan%d`.
     - `os_dep/linux/recv_linux.c` & `os_dep/linux/xmit_linux.c`: AP-mode DHCP UDP port rewrite `67 <-> 1067` with checksum adjustment.
     - `os_dep/linux/usb_intf.c`: set `0x00080000U` in `udev->dev.devt` on probe and clear on remove/failure to block AOA `usbfs` probing.
   - `build_8821au_ko.sh`: builds `modules/8821au.ko` against `C457/android_kernel_telechips_tcc897x` @ `3402d473...` with Geijoh's `sg2ev` prep/config, `compiler-gcc9.h` shim, empty `.scmversion`, and `gcc-9-arm-linux-gnueabi`.
2. **Daemon & Scripts (`package_usbwifi_hotspot/build_package.py`):**
   - Adds `8821au` adapter detection (`2357:011e`, `2357:011f`, `0bda:0811`, `0bda:a811`, `7392:a811`), `load_single_ko 8821au`, `/proc/modules` checks, `/proc/net/rtl8821au/<iface>` paths, and `rmmod 8821au` in `post.sh` / `preun.sh`.
   - Country code changed `KR` -> `CA` (`rtw_country_code`, runtime proc write, `wpa_supplicant.conf`).
   - `config/hotspot.conf` defaults: `USB_VID=2357`, `USB_PID=011e`, `MODULE_NAME=8821au.ko`, `AUTO_UPDATE=0`.
   - **`projection.carplay-aa` `tether` + `external-ap` support (fixes CarPlay audio staying on phone speakers):**
     - Renames `rtwlan0` -> `tether` while still down (`ip link set "$_iface" name tether`), skipping if a foreign `tether` interface already exists.
     - Atomically writes `/data/nemesis/epp/external-ap` (`umask 077`, mode `0600`) when the hotspot is up on our `tether` and `/data/nemesis/epp` exists.
     - Removes `/data/nemesis/epp/external-ap` on startup, adapter unplug, hotspot stop, and `preun.sh`.
3. **English UI (`package_usbwifi_hotspot/src_java/com/hkg/usbwifi/UsbWifiStatusMain.java`):**
   - Full English translation of all user-visible strings (retaining the 5 internal UTF-8 round-trip assertions inside `test-self`).
   - Recognizes `8821au` / TP-Link Archer T2U and renamed `tether` interface.
   - Disables upstream GitHub OTA by pointing `GITHUB_OTA_BASE_PATH` to `/GRT47/HKG_5W_USB_Wlan/none/ota` (`branch: "none"` in `ota/version.json`).

## Rebuilding

```sh
# 1. Build 8821au.ko (outputs package_usbwifi_hotspot/modules/8821au.ko)
chmod +x package_usbwifi_hotspot/kernel_build/build_8821au_ko.sh
./package_usbwifi_hotspot/kernel_build/build_8821au_ko.sh

# 2. Extract static ARMv7 wpa_supplicant & hostapd from ota/*.gz.b64 into package_usbwifi_hotspot/bins/
python3 - <<'PY'
import base64, gzip, hashlib, json
from pathlib import Path
ota = Path("ota")
bins = Path("package_usbwifi_hotspot/bins")
bins.mkdir(parents=True, exist_ok=True)
ver = json.loads((ota / "version.json").read_text(encoding="utf-8"))
for name in ("wpa_supplicant", "hostapd"):
    raw = gzip.decompress(base64.b64decode((ota / f"{name}.gz.b64").read_text()))
    assert hashlib.sha256(raw).hexdigest() == ver[f"sha256_{name}"]
    p = bins / name
    p.write_bytes(raw)
    p.chmod(0o755)
PY

# 3. Build NEMESIS package (outputs HKG_5W_USBWifi_Hotspot_T2U.zip)
#    Uses d8 from Android SDK (or javac + dalvik-exchange --dex --min-sdk-version=19)
python3 package_usbwifi_hotspot/build_package.py
```

## Credits & Licenses

- `GRT47/HKG_5W_USB_Wlan` — daemon, UI, packaging (`GPL-2.0-or-later`, see `LICENSE` and `THIRD_PARTY_NOTICES.md`)
- `morrownr/8821au-20210708` — driver source (`GPL-2.0`)
- `Geijoh/hmgapi-usb-wifi` & `dibble9012` — approach, build recipe, layout checker (`AGPL-3.0`)
- `package_usbwifi_hotspot/kernel_build/8821au-t2u-driver-changes.patch` — driver changes (`GPL-2.0`)
