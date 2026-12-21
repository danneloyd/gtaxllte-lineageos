#!/usr/bin/env python3
"""Check the signed Samsung images, OTA installer and live recovery ramdisk."""
from pathlib import Path
import hashlib, io, struct, subprocess, sys, zipfile

top, dist, signed, cert = map(Path, sys.argv[1:])
tree = top / 'device/samsung/gtaxllte'
sys.path.insert(0, str(tree / 'bootimg'))
import gtaxl_bootimg as g

def cpio(buf):
    pos = 0
    while True:
        h = buf[pos:pos+110]
        assert h[:6] == b'070701'
        n, size = int(h[94:102], 16), int(h[54:62], 16)
        name = buf[pos+110:pos+109+n].decode()
        if name == 'TRAILER!!!':
            return
        start = (pos+110+n+3) & ~3
        yield name, buf[start:start+size]
        pos = (start+size+3) & ~3

def decode(blob):
    return subprocess.check_output(['lz4','-dc'], input=blob)

def check_cert(data):
    with zipfile.ZipFile(io.BytesIO(data)) as store:
        assert [store.read(i) for i in store.namelist() if not i.endswith('/')] == [cert.read_bytes()]

with zipfile.ZipFile(signed) as tf, zipfile.ZipFile(next(dist.glob('lineage-*.zip'))) as ota:
    assert ota.testzip() is None
    script = ota.read('META-INF/com/google/android/updater-script').decode()
    assert 'gtaxllte' in script and 'format(' not in script and 'USERDATA' not in script
    assert script.index('gtaxl-ota.sh') < script.index('update_dynamic_partitions')
    assert script.index('"backup"') < script.index('update_dynamic_partitions') < script.index('"restore"')
    assert ota.read('install/bin/gtaxl-ota.sh') == (tree/'ota/gtaxl-ota.sh').read_bytes()
    assert ota.read('install/bin/backuptool.sh')
    assert ota.read('vbmeta.img') == tf.read('IMAGES/vbmeta.img')
    assert ota.read('boot.img') == tf.read('IMAGES/boot.img')
    assert b'release-keys' in ota.read('META-INF/com/android/metadata')
    check_cert(tf.read('SYSTEM/etc/security/otacerts.zip'))
    assert hashlib.sha1(tf.read('VENDOR/bin/hw/gpsd')).hexdigest() == '7ee3376bf4dcf4042dfb8e67c1d947a9321eadf0'
    for name in ['boot','recovery']:
        img = (dist / ('gtaxllte-'+name+'.img')).read_bytes()
        assert tf.read('IMAGES/'+name+'.img') == img
        p = 2048 + g.PAYLOAD_OFFSET
        h = struct.unpack_from('<8s10I', img, p)
        assert h[0] == b'GXPAYLD1'
        kernel = decode(img[p+h[2]:p+h[2]+h[3]])
        assert b'Linux version 7.3.10' in kernel
        if name == 'boot':
            boot_kernel = kernel
            assert len(img) <= 33554432
        else:
            assert kernel == boot_kernel
            assert len(img) <= g.RECOVERY_PARTITION
            ram = dict(cpio(decode(img[p+h[7]:p+h[7]+h[8]])))
            check_cert(ram['system/etc/security/otacerts.zip'])
            rc = ram['system/etc/init/gtaxl-recovery.rc']
            assert rc == (tree/'rootdir/etc/init/gtaxl-recovery.rc').read_bytes()
            assert b'939524096' in rc and b'toybox swapon' in rc
            assert b'toybox' in ram['system/bin/mkswap']
            for mod in ['stmfts','sm5703_fuelgauge','sm5703-charger']:
                assert any(f.endswith('/'+mod+'.ko') for f in ram), mod
print('Signed package, kernel, recovery ramdisk and updater checks passed.')

