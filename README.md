# LineageOS 24.0 · Galaxy Tab A 10.1 LTE

**Samsung SM-T585** · `gtaxllte` · Android 17 · Linux 7.3.9 · Unofficial

[Download the signed build](https://github.com/danneloyd/gtaxllte-lineageos/releases/tag/lineage-24.0-20261219) · [Installation](docs/INSTALL.md) · [Device tree](https://github.com/danneloyd/android_device_samsung_gtaxllte/tree/lineage-24.0) · [Build guide](docs/SETUP.md)

> [!WARNING]
> Developed on **SM-T585 LTE, rev06, 16 GB** only. The first install changes the partition table and erases internal data. Back up before starting. Do not flash on the SM-T580, S Pen variants, or an unknown layout. You accept the risk of data loss or damage.

## Hardware status

Based on testing during development on a physical tablet. The first release-signed package has been checked offline and awaits a clean-install report.

| Component | Status | Notes |
| --- | --- | --- |
| Boot, display and touch | ✅ Working | Setup wizard, launcher and touch input |
| Internal storage | ✅ Working | Device-specific dynamic partition layout |
| Wi-Fi | ✅ Working | Setup and internet access |
| SIM, LTE and SMS | ✅ Working | SIM PIN, mobile data and texting tested with modem autostart |
| Voice calls | 🟡 Partial | Operator audio heard, occasional clicks. Two-way audio, Bluetooth calls and VoLTE need separate testing |
| Vibration | ✅ Working | Android haptics and motor confirmed |
| Flashlight | ✅ Working | Tested during kernel bring-up |
| GPS / GNSS | 🟡 Partial | Samsung Kepler service starts. No confirmed outdoor satellite fix yet |
| Bluetooth, cameras, audio recording, sensors | ⚪ Unverified | Need separate reports on the LTE release |
| microSD and USB | 🟡 Partial | Recovery card access and ADB tested. Android hot-plug and OTG need confirmation |
| Updater | 🟡 Configured | Full ZIP feed on GitHub. Upgrade between two signed releases still pending |

For bug reports include the build date, hardware revision, steps and expected result. Remove personal data, location, SIM identifiers and serial numbers from logs.

## Installation and updates

Start with the [installation guide](docs/INSTALL.md). Use the matching Lineage Recovery. Download the partition converter **only for the original layout**. Returning to Samsung firmware requires restoring the layout first.

Future signed builds use **Settings → System → Updater** and the [GitHub feed](ota/585.json). The current version will not offer itself as an update. This project is independent of official LineageOS releases.

## Sources and thanks

- [LineageOS](https://github.com/LineageOS/android), [AOSP](https://source.android.com/), the [Linux stable maintainers](https://www.kernel.org/), Mesa and the wider mainline Android community for the operating system, recovery, Updater, kernel and graphics stack.
- **Alessandro Fontana** for the [original SM-T580 project](https://github.com/alessandro-fontana/gtaxlwifi-lineageos), [device tree](https://github.com/alessandro-fontana/android_device_samsung_gtaxlwifi), [kernel](https://github.com/alessandro-fontana/linux-exynos7870), [loader](https://github.com/alessandro-fontana/android_external_gtaxl-loader), [libcamera](https://github.com/alessandro-fontana/android_external_libcamera), partition tools and Android patches.
- **mikeNG, Simon1511 and Exynos7870-labs** for [LineageOS 21 on the T585](https://github.com/Exynos7870-labs/android_device_samsung_gtaxllte), [shared tablet audio and policy](https://github.com/Exynos7870-labs/android_device_samsung_gtaxl-common), [Samsung kernel drivers and GNSS firmware](https://github.com/Exynos7870-labs/android_kernel_samsung_exynos7870/tree/b8027e71ae0ca89719bb9a5fdc23956a9daaf2b4), [T585 radio and A720S GPS libraries](https://github.com/Exynos7870-labs/android_vendor_samsung_gtaxllte/tree/e04b985579688dd9359cd83ecc518250f532c374) and the [Samsung RIL client](https://github.com/Exynos7870-labs/android_hardware_samsung/tree/340c2b58099de516e76d33b1f10578e33df44f90/ril/libsecril-client).
- **Samsung and Android-FW-Dumps** for the [Galaxy M20 K140 GPS daemon](https://github.com/Android-FW-Dumps/samsung_m20lte_dump/blob/76bce1a93f4d20259a64a8d5f3aa92482202f68a/vendor/bin/hw/gpsd) used with the tablet's Kepler interface.
- **a3y17lte-mainline** for the [shared I²C controller](https://github.com/a3y17lte-mainline/kernel_samsung_exynos7870/commit/a3007390e41f480463a9a17c87706a73278e663c) and [audio mixer reference](https://github.com/a3y17lte-mainline/kernel_samsung_exynos7870/blob/b3e872e92c5b9f6543274f7becff1afc92e562f3/sound/soc/samsung/exynos7870-audmixer.c). **deadman96385** for the Galaxy J7 Pro [GNSS remoteproc](https://github.com/deadman96385/linux_kernel_exynos7870/commit/de0d6ef1bb17fa55ba3dc3df02edbd254ed79704) and [userspace reference](https://github.com/deadman96385/linux_pmaports/commit/1f7b0f833ad73d571e8941d282bdc0d484082494).
- **danneloyd** for LTE integration, hardware testing and releases, with AI-assisted development.

Samsung, Qualcomm and Google retain rights to their respective proprietary components. See the [binary inventory and hashes](https://github.com/danneloyd/android_device_samsung_gtaxllte/blob/lineage-24.0/proprietary-files.txt), [project manifest](local_manifests/gtaxllte.xml) and [patches](patches). Original source licenses apply.
