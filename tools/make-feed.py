#!/usr/bin/env python3
"""Read a signed full non-A/B OTA and print the LineageOS 24 update list."""
import argparse
import hashlib
import json
from pathlib import Path
from urllib.parse import quote
from zipfile import ZipFile

parser = argparse.ArgumentParser()
parser.add_argument("zip", type=Path)
parser.add_argument("tag")
parser.add_argument("--previous-feed", type=Path,
                    help="Reject OTA timestamps not newer than the published feed")
args = parser.parse_args()
with ZipFile(args.zip) as package:
    meta = dict(line.split("=", 1) for line in
                package.read("META-INF/com/android/metadata").decode().splitlines() if line)
    if (meta["pre-device"] != "gtaxllte" or meta["ota-type"] != "BLOCK"
            or "pre-build" in meta or "pre-build-incremental" in meta
            or "ota-wipe" in meta or "ota-downgrade" in meta):
        parser.error("Expected a full, non-wiping SM-T585 block OTA")
    if "META-INF/com/google/android/update-binary" not in package.namelist():
        parser.error("Missing recovery installer")
if args.previous_feed:
    previous = json.loads(args.previous_feed.read_text(encoding="utf-8"))
    if not isinstance(previous, list):
        parser.error("Expected a LineageOS 24 update list")
    if any(int(item["datetime"]) >= int(meta["post-timestamp"]) for item in previous):
        parser.error("Build timestamp must be newer than the published OTA")
with args.zip.open("rb") as stream:
    digest = hashlib.file_digest(stream, "sha256").hexdigest()
url = "https://github.com/danneloyd/gtaxllte-lineageos/releases/download/"
asset = dict(filename=args.zip.name, size=args.zip.stat().st_size, sha256=digest,
             os_patch_level=meta["post-security-patch-level"],
             os_sdk_level=int(meta["post-sdk-level"]),
             url=url + quote(args.tag, safe="") + "/" + quote(args.zip.name))
print(json.dumps([dict(datetime=int(meta["post-timestamp"]), type="unofficial",
                       version="24.0", files=[asset])], indent=2))
