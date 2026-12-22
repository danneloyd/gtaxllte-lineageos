# LineageOS 24.0 · Galaxy Tab A 10.1 LTE

**Samsung SM-T585** · `gtaxllte` · Android 17 · Linux 7.3.10 · Unofficial

[Download](https://github.com/danneloyd/gtaxllte-lineageos/releases/tag/lineage-24.0-20261222) · [Installation](docs/INSTALL.md) · [Device tree](https://github.com/danneloyd/android_device_samsung_gtaxllte/tree/lineage-24.0) · [Build guide](docs/SETUP.md)

Both CPU clusters can reach **1.69 GHz** on compatible units. This experimental overclock exceeds Samsung’s enabled limit. See the [release notes](https://github.com/danneloyd/gtaxllte-lineageos/releases/tag/lineage-24.0-20261222) before updating.

## Sources and thanks

Built on [Alessandro Fontana’s SM-T580 port](https://github.com/alessandro-fontana/gtaxlwifi-lineageos) and the work of [LineageOS](https://github.com/LineageOS) and [Exynos7870-labs](https://github.com/Exynos7870-labs).

<details>
<summary>Full credits and source links</summary>

- [LineageOS](https://github.com/LineageOS/android), [AOSP](https://source.android.com/), the [Linux stable maintainers](https://www.kernel.org/), Mesa and the wider mainline Android community for the operating system, recovery, Updater, kernel and graphics stack.
- **Alessandro Fontana** for the [original SM-T580 project](https://github.com/alessandro-fontana/gtaxlwifi-lineageos), [device tree](https://github.com/alessandro-fontana/android_device_samsung_gtaxlwifi), [kernel](https://github.com/alessandro-fontana/linux-exynos7870), [loader](https://github.com/alessandro-fontana/android_external_gtaxl-loader), [libcamera](https://github.com/alessandro-fontana/android_external_libcamera), partition tools and Android patches.
- **K9100ii and the Exynos7870-labs contributors** for the [LineageOS 21 CPU frequency policy](https://github.com/Exynos7870-labs/android_kernel_samsung_exynos7870/commit/d3126d08a4b1d164c6d9fc03382eafec6c59d67c) and [SM5703 torch and USB power handling](https://github.com/Exynos7870-labs/android_kernel_samsung_exynos7870/blob/b8027e71ae0ca89719bb9a5fdc23956a9daaf2b4/drivers/leds/sm5703_fled.c#L428-L468).
- **mikeNG, Simon1511 and Exynos7870-labs** for [LineageOS 21 on the T585](https://github.com/Exynos7870-labs/android_device_samsung_gtaxllte), [shared tablet audio and policy](https://github.com/Exynos7870-labs/android_device_samsung_gtaxl-common), [Samsung kernel drivers and GNSS firmware](https://github.com/Exynos7870-labs/android_kernel_samsung_exynos7870/tree/b8027e71ae0ca89719bb9a5fdc23956a9daaf2b4), [T585 radio and A720S GPS libraries](https://github.com/Exynos7870-labs/android_vendor_samsung_gtaxllte/tree/e04b985579688dd9359cd83ecc518250f532c374) and the [Samsung RIL client](https://github.com/Exynos7870-labs/android_hardware_samsung/tree/340c2b58099de516e76d33b1f10578e33df44f90/ril/libsecril-client).
- **Samsung and Android-FW-Dumps** for the [Galaxy M20 K140 GPS daemon](https://github.com/Android-FW-Dumps/samsung_m20lte_dump/blob/76bce1a93f4d20259a64a8d5f3aa92482202f68a/vendor/bin/hw/gpsd) used with the tablet's Kepler interface.
- **a3y17lte-mainline** for the [shared I²C controller](https://github.com/a3y17lte-mainline/kernel_samsung_exynos7870/commit/a3007390e41f480463a9a17c87706a73278e663c) and [audio mixer reference](https://github.com/a3y17lte-mainline/kernel_samsung_exynos7870/blob/b3e872e92c5b9f6543274f7becff1afc92e562f3/sound/soc/samsung/exynos7870-audmixer.c). **deadman96385** for the Galaxy J7 Pro [GNSS remoteproc](https://github.com/deadman96385/linux_kernel_exynos7870/commit/de0d6ef1bb17fa55ba3dc3df02edbd254ed79704) and [userspace reference](https://github.com/deadman96385/linux_pmaports/commit/1f7b0f833ad73d571e8941d282bdc0d484082494).

Samsung, Qualcomm and Google retain rights to their respective proprietary components. See the [binary inventory and hashes](https://github.com/danneloyd/android_device_samsung_gtaxllte/blob/lineage-24.0/proprietary-files.txt), [project manifest](local_manifests/gtaxllte.xml) and [patches](patches). Original source licenses apply.

</details>
