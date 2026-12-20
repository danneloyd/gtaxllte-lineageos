# Install LineageOS 24.0 · SM-T585 LTE

Tested on **rev06 · 16 GB**. Already using this signed release? Update via **Settings → System → Updater**.

> First installation erases internal storage. Back up your data and EFS. Flash at your own risk. I am not responsible for damage or data loss.

## 1. Install recovery

Enable **OEM unlocking**. Power off, hold **Volume Down + Home + Power**, then press **Volume Up**. Connect USB.

In Odin, load [the AP package](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/gtaxllte-odin-AP.tar.md5) under **AP**. Leave **Re-Partition** off and click **Start**.

<details>
<summary>Linux · Heimdall instead of Odin</summary>

Download [boot](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/gtaxllte-boot.img) and [recovery](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/gtaxllte-recovery.img), then run

```sh
heimdall flash --BOOT gtaxllte-boot.img --RECOVERY gtaxllte-recovery.img
```

</details>

At restart, hold **Volume Up + Home + Power** to enter Lineage Recovery.

## 2. Install the ROM

Download the [ROM](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip) and [partition tool](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/gtaxllte-repartition.zip) into [Platform Tools](https://developer.android.com/tools/releases/platform-tools). Open a terminal there (Command Prompt on Windows).

**Original Samsung layout only.** Stop if the layout is unknown. Select **Apply update → Apply from ADB** before each command. Continue only after success.

```sh
adb sideload gtaxllte-repartition.zip
```

```sh
adb sideload lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip
```

Select **Reboot system now**.

<details>
<summary>Return to Samsung firmware</summary>

On this port’s V3 layout, sideload the [restore tool](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/gtaxllte-revert-to-factory.zip). This erases data. Enter Download Mode and perform a full clean SM-T585 firmware flash with Odin.

</details>
