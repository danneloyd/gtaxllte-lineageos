#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Run from the Android source root on a fresh checkout.
set -eu
tools=$(cd "$(dirname "$0")" && pwd)
kernel=kernel/mainline/exynos7870-mainline
ref=${1:?Samsung Lineage 21 kernel repository or gnss_firmware.bin.ihex required}
test "$(git -C "$kernel" rev-parse HEAD)" = 405038d55f42f9389d614bd2060851ac3561141e
test -z "$(git -C "$kernel" status --porcelain)"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/stable.xz" "$tmp/stable"; rmdir "$tmp"' EXIT
curl -fsSL --retry 3 https://cdn.kernel.org/pub/linux/kernel/v7.x/incr/patch-7.3.8-9.xz -o "$tmp/stable.xz"
echo "d46074599e26a35fcf8b7490d3cb80b4206720061851f24d2eb5a619b61265f2  $tmp/stable.xz" | sha256sum -c -
xz -dc "$tmp/stable.xz" > "$tmp/stable"
# Stable replaces the donor's narrower fs_struct guard.
echo "2bc3f31503ec349cef300680ccc83f5f3291f0d84dbe752b89a599b3ecc313a3  $kernel/fs/fs_struct.c" | sha256sum -c -
patch -d "$kernel" --batch -F0 -p1 < "$tools/738-before-stable.patch"
patch -d "$kernel" --batch -F0 -p1 < "$tmp/stable"
echo "17088cc2668e13e5cf5b0427c9781aa7517efe52c429feed3ccd411ea7bbe197  $kernel/fs/fs_struct.c" | sha256sum -c -
sh device/samsung/gtaxllte/kernels/exynos7870/prepare-kepler.sh "$kernel" "$ref"
