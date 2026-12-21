#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Run from the Android tree. Keep the donor touchscreen and MMC fixes.
set -eu
tools=$(cd "$(dirname "$0")" && pwd)
sh "$tools/prepare-739.sh" "$@"
kernel=kernel/mainline/exynos7870-mainline
tmp=$(mktemp -d)
trap 'rm -f "$tmp/stable.xz" "$tmp/stable"; rmdir "$tmp"' EXIT
curl -fsSL --retry 3 https://cdn.kernel.org/pub/linux/kernel/v7.x/incr/patch-7.3.9-10.xz -o "$tmp/stable.xz"
echo "1a55c4819aab58b0dc07c1db5f2962f8a0c8ce009dae945064b1bd6252040a50  $tmp/stable.xz" | sha256sum -c -
xz -dc "$tmp/stable.xz" > "$tmp/stable"
cd "$kernel"
# The donor replaced stmfts_sysfs_read_status and already clears MMC request flags.
echo "aeae6e8b61d111dd727faf062ef055c971ecceed42316205bd39b4cd68fd7d1c  drivers/input/touchscreen/stmfts.c" | sha256sum -c -
echo "dc5441acef393ebd3403028dfefa8daccf0994659b587ba5305b555bdd64f7dd  drivers/mmc/core/queue.c" | sha256sum -c -
git apply --exclude=drivers/mmc/core/queue.c --exclude=drivers/input/touchscreen/stmfts.c "$tmp/stable"
grep -qx 'SUBLEVEL = 10' Makefile
