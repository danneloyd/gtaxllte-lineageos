# Install LineageOS 24.0 · SM-T585 LTE

Tested on **rev06 · 16 GB**. For updates use **Settings → System → Updater**. Skip repartitioning when updating.

> First installation erases internal storage. Back up your data and EFS. Flash at your own risk. I am not responsible for damage or data loss.

## 1. Install recovery

Enable **OEM unlocking**. Power off, hold **Volume Down + Home + Power**, then press **Volume Up**. Connect USB.

In Odin, load [the AP package](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/gtaxllte-odin-AP.tar.md5) under **AP**. Leave **Re-Partition** off and click **Start**.

<details>
<summary>Linux · Heimdall instead of Odin</summary>

Download [boot](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/gtaxllte-boot.img) and [recovery](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/gtaxllte-recovery.img), then run

```sh
heimdall flash --BOOT gtaxllte-boot.img --RECOVERY gtaxllte-recovery.img
```

</details>

At restart, hold **Volume Up + Home + Power** to enter Lineage Recovery.

## 2. Install the ROM

Download the [ROM](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/lineage-24.0-20261222-UNOFFICIAL-gtaxllte.zip) and [partition tool](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/gtaxllte-repartition.zip) into [Platform Tools](https://developer.android.com/tools/releases/platform-tools). Open a terminal there (Command Prompt on Windows).

**Original Samsung layout only.** Stop if the layout is unknown. Select **Apply update → Apply from ADB** before each command. Continue only after success.

```sh
adb sideload gtaxllte-repartition.zip
```

**Required after repartitioning:** Select **Advanced → Reboot to recovery**, even if the installer says no reboot is needed.

Once Lineage Recovery restarts, select **Apply update → Apply from ADB** again and sideload the ROM.

```sh
adb sideload lineage-24.0-20261222-UNOFFICIAL-gtaxllte.zip
```

Optional Google apps · Sideload MindTheGapps for Android 17 arm64 now, before the first boot.

Select **Reboot system now**.

<details>
<summary>Return to Samsung firmware</summary>

On this port’s V3 layout, sideload the [restore tool](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261222/gtaxllte-revert-to-factory.zip). This erases data. Enter Download Mode and perform a full clean SM-T585 firmware flash with Odin.

</details>
