# SPDX-License-Identifier: Apache-2.0
"""Replace the recovery OTA certificate inside the nested Samsung payload."""
from pathlib import Path
import struct, subprocess, sys, zipfile, io
tree, target, cert = map(Path, sys.argv[1:])
sys.path.insert(0, str(tree / 'bootimg'))
import gtaxl_bootimg as g
with zipfile.ZipFile(target) as z:
    b = z.read('BOOTABLE_IMAGES/recovery.img')
offset = 2048 + g.PAYLOAD_OFFSET
fields = struct.unpack_from('<8s10I', b, offset)
assert fields[:2] == (b'GXPAYLD1', 1)
raw = subprocess.check_output(['lz4', '-dc'], input=b[offset + fields[7]:offset + fields[7] + fields[8]])
cmdline = b[offset + fields[9]:offset + fields[9] + fields[10]]
buf = io.BytesIO()
with zipfile.ZipFile(buf, 'w') as z:
    z.write(cert, cert.name)
pos = 0
while True:
    h = raw[pos:pos + 110]
    assert h[:6] == b'070701'
    n = int(h[94:102], 16)
    s = int(h[54:62], 16)
    name = raw[pos + 110:pos + 109 + n]
    start = pos + 110 + n + 3 & ~3
    end = start + s + 3 & ~3
    if name == b'system/etc/security/otacerts.zip':
        break
    pos = end
assert raw[start:start + 2] == b'PK'
new = buf.getvalue()
ram = raw[:pos + 54] + ('%08x' % len(new)).encode() + raw[pos + 62:start] + g.pad(new, 4) + raw[end:]
packed = subprocess.check_output(['lz4', '-l', '-12', '-c'], input=ram)
assert subprocess.check_output(['lz4', '-dc'], input=packed) == ram
p = 2048 + g.PAYLOAD_OFFSET
fields = list(struct.unpack_from('<8s10I', b, p))
assert fields[0] == b'GXPAYLD1'
payload = b[p:p + fields[7]] + packed
payload = g.pad(payload, 4096)
fields[8] = len(packed)
fields[9] = len(payload)
kernel = b[2048:p] + struct.pack('<8s10I', *fields) + payload[48:] + cmdline
dtstart = 2048 + len(g.pad(b[2048:2048 + struct.unpack_from('<I', b, 8)[0]]))
dt = b[dtstart:dtstart + struct.unpack_from('<I', b, 40)[0]]
assert g.samsung_bootimg(b[2048:2048 + struct.unpack_from('<I', b, 8)[0]], b'', dt) == b
img = g.samsung_bootimg(kernel, b'', dt)
assert len(img) <= g.RECOVERY_PARTITION
Path('BOOTABLE_IMAGES').mkdir(exist_ok=True)
Path('BOOTABLE_IMAGES/recovery.img').write_bytes(img)
print('recovery', len(img))
