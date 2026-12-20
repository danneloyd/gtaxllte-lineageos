# Install LineageOS 24.0 · SM-T585 LTE

> Back up your data and EFS. First installation erases internal storage. Flash at your own risk. I am not responsible for damage or data loss.

### 1. Install Lineage Recovery

Enable **OEM unlocking**. Power off, hold **Volume Down + Home + Power**, then press **Volume Up**. Connect USB.

In Odin, select the [AP package](https://github.com/danneloyd/android_device_samsung_gtaxllte/releases/download/lineage-24.0-20261219/gtaxllte-odin-AP.tar.md5) under **AP**, leave **Re-Partition** off and click **Start**. At restart, hold **Volume Up + Home + Power** to enter recovery.

### 2. Install LineageOS

In recovery, choose **Apply update → Apply from ADB** before each command. Run them from [Platform Tools](https://developer.android.com/tools/releases/platform-tools) on your computer.

**Original Samsung layout only** · Sideload the [partition tool](https://github.com/danneloyd/android_device_samsung_gtaxllte/releases/download/lineage-24.0-20261219/gtaxllte-repartition.zip) once. Skip this if already on this port’s V3 layout. Stop if unsure.

```sh
adb sideload gtaxllte-repartition.zip
```

After success, sideload the [ROM](https://github.com/danneloyd/gtaxllte-lineageos/releases/download/lineage-24.0-20261219/lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip).

```sh
adb sideload lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip
```

Select **Reboot system now**. For future updates use **Settings → System → Updater**.
