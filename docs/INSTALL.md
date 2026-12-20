# Install LineageOS 24.0 on SM-T585

> [!WARNING]
> Only the **Galaxy Tab A 10.1 (2016) LTE, SM-T585, rev06, 16 GB** was used for development. Stop if your hardware or current layout is different or uncertain. First installation erases internal data and changes the partition table. Keep an off-device backup, including your own EFS, and matching Samsung firmware for recovery. Flash at your own risk.

Use the [signed release files](https://github.com/danneloyd/gtaxllte-lineageos/releases/tag/lineage-24.0-20261219) together. Verify them against SHA256SUMS before flashing. Use a charged tablet, a reliable data cable and [Android Platform Tools](https://developer.android.com/tools/releases/platform-tools). On Windows install the Samsung USB driver and run adb from the platform-tools folder.

## Choose your starting point

- **Original SM-T585 layout** → steps 1–3.
- **Already on this port's V3 layout with different signing keys** → step 1, then **Factory reset → Format data / factory reset** in the new recovery, then step 3. Skip repartitioning.
- **Already on a signed release from this project** → use Settings → System → Updater when a newer release is available. For manual updates use step 3 only. Back up first.
- **Any other partition layout** → stop. Do not mix migration tools from other ROMs.

## 1. Install the matching Lineage Recovery

Enable OEM unlocking in Developer options and ensure custom images are allowed. Power off. Hold **Volume Down + Home + Power**, then confirm Download Mode with **Volume Up**.

Choose one method. On Windows load `gtaxllte-odin-AP.tar.md5` in Odin's **AP** slot. Leave **Re-Partition off**, use no PIT and start the flash. Alternatively flash both raw images with Heimdall on Linux.

```sh
heimdall flash --BOOT gtaxllte-boot.img --RECOVERY gtaxllte-recovery.img
```

Boot straight to recovery with **Volume Up + Home + Power** at restart. Confirm you see Lineage Recovery. Use this recovery for signature checks and OTA. Samsung factory recovery cannot install this ROM. Other recoveries, including TWRP, have not been verified with this signed package.

## 2. Convert the original partition table once

In recovery select **Apply update → Apply from ADB**, then run on the computer

```sh
adb sideload gtaxllte-repartition.zip
```

This creates super, vbmeta, metadata and misc. Wait for success on the tablet. On any failure stop and save the recovery log. Do not repeat the conversion blindly.

## 3. Install Android

Choose **Apply update → Apply from ADB** again and run

```sh
adb sideload lineage-24.0-20261219-UNOFFICIAL-gtaxllte.zip
```

For a newer release substitute its ZIP name. Never bypass signature errors. After recovery reports success choose **Reboot system now**. First boot takes longer than usual.

## Return to Samsung firmware

Back up first. From this port's V3 layout sideload `gtaxllte-revert-to-factory.zip` in the matching recovery. **This wipes data and restores the partition layout only.** After success enter Download Mode and perform a full clean Odin flash of the correct SM-T585 firmware. Do not boot Android between those steps.
