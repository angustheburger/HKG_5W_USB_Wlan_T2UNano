# HKG Gen5W USB Wi-Fi Hotspot (TP-Link Archer T2U Nano Fork)

This is a version of the [GRT47/HKG_5W_USB_Wlan](https://github.com/GRT47/HKG_5W_USB_Wlan) project (based on v2.0.12) adapted for one specific car and one specific Wi-Fi adapter.

It lets the car's head unit use a plug-in USB Wi-Fi adapter, so you can:

- **Run a hotspot** — the car creates a Wi-Fi network that a phone can join for wireless CarPlay or Android Auto.
- **Connect to Wi-Fi** — the car joins a nearby Wi-Fi network instead.
- **Fix CarPlay audio** — this fork is set up so CarPlay audio plays through the car, not the phone's speakers.

The on-screen dashboard is in English.

## Compatibility

This fork was made for:

- **Car:** 2023 Hyundai Elantra N (Canada), CN7N23
- **Head unit:** Gen5W, Telechips `tcc803x`, Android 4.4.2, kernel `3.18.24-tcc`, running NEMESIS
- **Wi-Fi adapter:** TP-Link Archer T2U Nano — Realtek RTL8811AU / 8821AU (`2357:011e`)

Recognised adapters (all Realtek RTL8811AU / 8821AU family):

- `2357:011e` — TP-Link Archer T2U Nano (default target)
- `2357:011f` — TP-Link Archer T2U
- `2357:0120` — TP-Link Archer T2U Plus
- `0bda:0811` and `0bda:a811` — Realtek vendor IDs for generic/OEM adapters on this chipset; no single exact retail model
- `7392:a811` — Edimax adapter based on the RTL8811AU

It is set for Canada (`CA`) country code, and automatic updates from the upstream project are turned off — use this fork's package instead.

## Installing and using it

1. Install the included NEMESIS package, `HKG_5W_USBWifi_Hotspot_T2U.zip`, using NEMESIS.
2. Plug in the TP-Link Archer T2U Nano adapter.
3. Open the dashboard from NEMESIS, or press and hold the **[MAP]** button for 3 seconds.

From the dashboard you can:

- Switch between **Hotspot** and **Wi-Fi Client** mode.
- Change the hotspot name and password.
- See whether the hotspot is active and which devices are connected.

## Rebuilding (developers only)

1. Build the driver:

   ```sh
   chmod +x package_usbwifi_hotspot/kernel_build/build_8821au_ko.sh
   ./package_usbwifi_hotspot/kernel_build/build_8821au_ko.sh
   ```

   This produces `package_usbwifi_hotspot/modules/8821au.ko`.

2. Extract the `wpa_supplicant` and `hostapd` files from `ota/*.gz.b64` into `package_usbwifi_hotspot/bins/`, checking them against the hashes in `ota/version.json`.

3. Build the NEMESIS package:

   ```sh
   python3 package_usbwifi_hotspot/build_package.py
   ```

   This produces `HKG_5W_USBWifi_Hotspot_T2U.zip`. It needs `d8` from the Android SDK (or `javac` plus `dalvik-exchange --dex --min-sdk-version=19`).

## Credits and licenses

- [GRT47/HKG_5W_USB_Wlan](https://github.com/GRT47/HKG_5W_USB_Wlan) — original daemon, UI, and packaging. Licensed under GPL-2.0-or-later; see [`LICENSE`](LICENSE) and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
- `morrownr/8821au-20210708` — driver source (GPL-2.0).
- `Geijoh/hmgapi-usb-wifi` and `dibble9012` — build approach and layout checking (AGPL-3.0).
- The T2U driver changes in `package_usbwifi_hotspot/kernel_build/8821au-t2u-driver-changes.patch` are GPL-2.0.
