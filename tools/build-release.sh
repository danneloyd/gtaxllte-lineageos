#!/bin/bash
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Builds the files of a release from the current build, as LineageOS's build
# servers do: target files signed with sign_target_files_apks, then the
# install package from ota_from_target_files. Run it after
# `m target-files-package otatools`.
#
#   build-release.sh <output-dir>
#
# Output:
#   gtaxllte-boot.img                BOOT: the loader with kernel, DTB, ramdisk
#   gtaxllte-recovery.img            RECOVERY: the loader with the recovery
#   gtaxllte-repartition.zip         once, before the first install
#   lineage-<version>.zip          signed full OTA with addon.d support
#   gtaxllte-revert-to-factory.zip   back to the factory partition table
#   gtaxllte-odin-AP.tar.md5         both images for Odin's AP slot
#   SHA256SUMS
#
# Refuses target files older than the device tree, and images carrying
# files no package declares: modules built by hand with `m <module>` stay in
# the staging directories, which the images are made from.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
TOP=${TOP:-${ANDROID_BUILD_TOP:?run source build/envsetup.sh first, or set TOP}}
OUT=${OUT:-$TOP/out/target/product/gtaxllte}
BUILT_DEV=${BUILT_DEV:-$TOP/device/samsung/gtaxllte}
KEYS=${KEYS:-vendor/lineage-priv/keys}
# Next to a device tree (the development repository) that tree must be the
# one the build used; elsewhere the build's own device tree is checked.
DEV=$(cd "$HERE/.." && pwd)
[ -f "$DEV/device.mk" ] || DEV=$BUILT_DEV
R=$(realpath -m "${1:?output dir}")
die() { echo "build-release: $*" >&2; exit 1; }

# the device tree the build used is the repository's
# (diff exits 1 on differences: under pipefail the output is read first)
if [ "$DEV" != "$BUILT_DEV" ]; then
	DIFFS=$(diff -rq "$DEV" "$BUILT_DEV" | grep -vE '\.patches|boot-cmdline|firmware|proprietary|keys|tools|tests|__pycache__' || true)
	[ -z "$DIFFS" ] || { echo "$DIFFS" >&2; die "the device tree differs from the one the build used: copy it, then rebuild"; }
fi
TF=$OUT/obj/PACKAGING/target_files_intermediates/lineage_gtaxllte-target_files.zip
[ -f "$TF" ] || die "no target files: m target-files-package otatools"
# the target files are newer than every file of the device tree
NEWER=$(find "$BUILT_DEV" -type f -newer "$TF" | head -3)
[ -z "$NEWER" ] || die "target files older than $NEWER: m target-files-package otatools"

# The device's test apps and tools, and any gtaxl-* file the device tree
# does not name, stop the release.
mapfile -t TESTS < <(cat "$DEV"/tests/*/Android.bp 2>/dev/null | sed -n 's/^[[:space:]]*name: "\(.*\)",/\1/p')
DECLARED=$(find "$DEV" \( -name '*.mk' -o -name Android.bp -o -name '*.rc' -o -name '*.xml' \) \
	-not -path "$DEV/tests/*" -not -path "$DEV/tools/*" -exec cat {} +)
STRAY=$(unzip -Z1 "$TF" | grep -E '^(SYSTEM|SYSTEM_EXT|PRODUCT|VENDOR|ODM)/[^/].*[^/]$' | while read -r f; do
	b=${f##*/}
	for t in "${TESTS[@]}"; do
		[ "$b" = "$t" ] || [ "$b" = "$t.apk" ] && { echo "$f"; continue 2; }
	done
	case $b in gtaxl-*) grep -qF -- "$b" <<<"$DECLARED" || echo "$f";; esac
done)
[ -z "$STRAY" ] || { echo "$STRAY" >&2; die "files no package declares: m installclean, then m target-files-package otatools"; }

VERSION=$(sed -n 's/^ro.lineage.version=//p' "$OUT/product/etc/build.prop")
[[ $VERSION =~ ^24[.]0-[0-9]{8}-UNOFFICIAL-gtaxllte$ ]] || die "unexpected version: $VERSION"
INSTALL_ZIP=lineage-$VERSION.zip

mkdir -p "$R"
[ -z "$(ls -A "$R")" ] || die "use an empty output directory"
T=$(mktemp -d "${TMPDIR:-/tmp}/gtaxl-release.XXXXXX"); trap 'rm -rf "$T"' EXIT

# as on the wiki's signing page (signing_builds), with this build's keys;
# PATH and the releasetools come from the tree's host output
export PYTHONDONTWRITEBYTECODE=1
export PATH=$TOP/out/host/linux-x86/bin:$PATH
K=$(cd "$TOP" && realpath "$KEYS")
( cd "$T"
  python3 "$HERE/recovery-cert.py" "$BUILT_DEV" "$TF" "$K/releasekey.x509.pem"
  zip -q -0 "$TF" --out unsigned.zip BOOTABLE_IMAGES/recovery.img
)
args=(-o -d "$K" -k build/make/target/product/security/nfc="$K/nfc")
for part in vbmeta recovery; do
    args+=("--avb_${part}_key" "$K/avb.pem" "--avb_${part}_algorithm" SHA256_RSA4096)
done
for key in "$K"/com.*.pk8; do
    name=$(basename "$key" .pk8)
    args+=(-e "$name.apex=$K/$name" --extra_apex_payload_key "$name.apex=$K/$name.pem")
done
( cd "$TOP" && sign_target_files_apks "${args[@]}" "$T/unsigned.zip" "$T/signed-target_files.zip" ) \
	> "$R/sign.log" 2>&1 || { tail -20 "$R/sign.log" >&2; die "sign_target_files_apks failed, see $R/sign.log"; }
( cd "$TOP" && ota_from_target_files -k "$KEYS/releasekey" --block --backup=true \
	"$T/signed-target_files.zip" "$R/$INSTALL_ZIP" ) \
	> "$R/ota.log" 2>&1 || { tail -20 "$R/ota.log" >&2; die "ota_from_target_files failed, see $R/ota.log"; }
if [ -n "${SIGNED_TARGET_FILES:-}" ]; then
    [ ! -e "$SIGNED_TARGET_FILES" ] || die "signed target already exists"
    ln "$T/signed-target_files.zip" "$SIGNED_TARGET_FILES" || cp "$T/signed-target_files.zip" "$SIGNED_TARGET_FILES"
fi
unzip -p "$T/signed-target_files.zip" IMAGES/recovery.img > "$R/gtaxllte-recovery.img"
unzip -p "$T/signed-target_files.zip" IMAGES/boot.img > "$R/gtaxllte-boot.img"
TOP="$TOP" KEY="$K/releasekey" \
	"$HERE/repartition/repartition-zip.sh" "$R/gtaxllte-repartition.zip" >/dev/null
TOP="$TOP" KEY="$K/releasekey" \
	"$HERE/revert/revert-zip.sh" "$R/gtaxllte-revert-to-factory.zip" >/dev/null

# Odin: one tar for the AP slot, flashing BOOT and RECOVERY together. Plain
# .img entries named after the PIT partitions, ustar, and the md5 line Odin
# checks appended at the end, as in Samsung's own AP_*.tar.md5.
cmp "$T/BOOTABLE_IMAGES/recovery.img" "$R/gtaxllte-recovery.img"
for z in "$R"/*.zip; do check_ota_package_signature "$K/releasekey.x509.pem" "$z"; done
cp "$R/gtaxllte-boot.img" "$T/boot.img"
cp "$R/gtaxllte-recovery.img" "$T/recovery.img"
( cd "$T" && tar -H ustar --owner=0 --group=0 -cf gtaxllte-odin-AP.tar boot.img recovery.img \
	&& md5sum -t gtaxllte-odin-AP.tar >> gtaxllte-odin-AP.tar )
mv "$T/gtaxllte-odin-AP.tar" "$R/gtaxllte-odin-AP.tar.md5"

( cd "$R" && sha256sum gtaxllte-boot.img gtaxllte-recovery.img gtaxllte-repartition.zip \
	"$INSTALL_ZIP" gtaxllte-revert-to-factory.zip gtaxllte-odin-AP.tar.md5 > SHA256SUMS )
echo
grep -m1 '^ro.lineage.version=' "$OUT/product/etc/build.prop" || true
ls -l "$R"
cat "$R/SHA256SUMS"
