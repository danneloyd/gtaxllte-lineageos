# Install LineageOS 24.0 · SM-T585 LTE

> [!WARNING]
> Flash at your own risk. I am not responsible for damage or data loss.

**Tested hardware** · Samsung Galaxy Tab A 10.1 (2016) LTE · SM-T585 · rev06 · 16 GB

[Download release files](https://github.com/danneloyd/gtaxllte-lineageos/releases/tag/lineage-24.0-20261219) · [Android Platform Tools](https://developer.android.com/tools/releases/platform-tools)

## Already running a signed build?

Open **Settings → System → Updater**. For a manual update, follow step 3 only.

## First installation

**Back up your files and EFS. This wipes internal storage.** Use only the model and layout listed here. Keep the ZIPs on your computer. Open a terminal in the platform-tools folder with the ZIPs. In Windows PowerShell use `.\adb` instead of `adb`.

### 1. Flash Lineage Recovery

Enable **OEM unlocking** in Developer options. Power off, then hold **Volume Down + Home + Power** and confirm with **Volume Up**. Connect USB.

- **Windows** — Install the Samsung USB driver. In Odin select `gtaxllte-odin-AP.tar.md5` under **AP**, leave **Re-Partition** off and click **Start**.
- **Linux** — Run `heimdall flash --BOOT gtaxllte-boot.img --RECOVERY gtaxllte-recovery.img`.

At restart, hold **Volume Up + Home + Power** to enter Lineage Recovery.

### 2. Prepare storage once

- **Original Samsung layout** — Select **Apply update → Apply from ADB**, then run the command below.
- **Already on this port’s V3 layout with different keys** — Choose **Factory reset → Format data / factory reset**, then skip to step 3.
- **Other or unknown layout** — Stop here.

```sh
adb sideload gtaxllte-repartition.zip
```

### 3. Install the ROM

Choose **Apply update → Apply from ADB** and run

```sh
adb sideload lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip
```

Use the matching filename for newer builds. Stop on installation or signature errors. After success choose **Reboot system now**.

<details>
<summary>Return to Samsung firmware</summary>

Back up first. On this port’s V3 layout, sideload `gtaxllte-revert-to-factory.zip` in Lineage Recovery. This wipes data and restores the original partition table. Enter Download Mode immediately after success and flash the full SM-T585 stock firmware with Odin.

</details>
