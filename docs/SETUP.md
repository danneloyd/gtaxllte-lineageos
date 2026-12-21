# Build LineageOS 24.0 for SM-T585 (gtaxllte)

Use a Linux build host prepared for LineageOS, with repo, Git LFS, binutils, lz4, zip and aarch64-linux-gnu-gcc. Clone [this project](https://github.com/danneloyd/gtaxllte-lineageos) to ~/gtaxllte-lineageos. Work from a clean checkout. Branches may move, so a later sync will not necessarily reproduce the release byte for byte.

In what follows, `REPO` is where this repository is and `TOP` where the
LineageOS tree goes:

```sh
export REPO=~/gtaxllte-lineageos TOP=~/lineage
```

## 1. Sources

```sh
mkdir -p $TOP && cd $TOP
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
mkdir -p .repo/local_manifests
cp $REPO/local_manifests/gtaxllte.xml .repo/local_manifests/
repo sync -c --no-clone-bundle -j8
```

The local manifest adds the device tree, the kernel, the loader,
`device/mainline/common` and the projects it needs, and the camera's
libcamera: TI's Android branch with this device's commits.

## 2. Changes to other projects

Until they are merged, some projects need the commits in `patches/`, one
directory per project:

```sh
P=$REPO/patches
while read dir series; do
  git -C $TOP/$dir am -q $P/$series/*.patch || exit 1
done << 'END'
frameworks/base                    frameworks_base
hardware/interfaces                hardware_interfaces
external/minigbm-upstream          external_minigbm-upstream
hardware/linaro/libpm              hardware_linaro_libpm
external/v4l2_codec2               external_v4l2_codec2
external/tinyhal                   external_tinyhal
packages/apps/Aperture             packages_apps_Aperture
external/mesa                      external_mesa
END
```

Nothing may print `FAILED`. A `repo sync` undoes all of this: apply it
again afterwards.

## 3. Kernel and vendor files

Pass a local clone of [the Samsung kernel mirror](https://github.com/Exynos7870-labs/android_kernel_samsung_exynos7870) containing commit b8027e71ae0ca89719bb9a5fdc23956a9daaf2b4. The helper applies the Linux 7.3.10 update and LTE patches, then verifies the GNSS firmware.

```sh
cd "$TOP"
sh "$REPO/tools/prepare-7310.sh" "$HOME/android_kernel_samsung_exynos7870"
cd device/samsung/gtaxllte
./extract-files.py /path/to/extracted-files
```

Supply your own extracted files matching proprietary-files.txt, including vendor/bin/hw/gpsd from the M20. See the [credits](../README.md#sources-and-thanks) for provenance.

## 4. Compile

```sh
cd "$TOP"
source build/envsetup.sh
lunch lineage_gtaxllte-cp2a-userdebug
m target-files-package otatools
```

## 5. Independent releases

Follow [LineageOS signing guidance](https://wiki.lineageos.org/signing_builds). Keep private keys outside Git. Set KEYS to an absolute private directory with releasekey, platform, shared, media, networkstack, bluetooth, sdk_sandbox and nfc certificate pairs, avb.pem (RSA4096), and container pairs and payload PEMs named for each non-presigned APEX in META/apexkeys.txt. Use your own updater URI in the device tree before compiling a fork.

Run bash "$REPO/tools/build-release.sh" /path/to/empty-output from the build environment. The helper replaces the nested recovery certificate before signing. Verify all images, install on test hardware and check the matching recovery before distribution. The release key cannot be recovered from the public certificate.

## 6. OTA publishing

Use tools/make-feed.py with the signed full ZIP and GitHub release tag, passing --previous-feed ota/585.json. Redirect to a temporary file. Publish the exact asset first, confirm its SHA-256, then replace ota/585.json. Do not reuse timestamps or change keys between updates.
