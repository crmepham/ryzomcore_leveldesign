"""compare_packs.py <pack dir a> <pack dir b>

Compares two pack.sh outputs: for every .packed_sheets file of the client and the shard the
dependency block (file names and dates) is skipped and the container (the serialized map of sheet id
to sheet) is compared byte for byte; lmconts.packed and tab/visual_slot.tab are compared whole.
Exits 1 when anything differs or a pack is missing.

Some files serialize uninitialized members and can differ between two packs of the same tree:
- client lmconts.packed (IPrimitive::_ChildId of the default-built continent zones) and client
  continent.packed_sheets: world data, not sheets; equal-length differences in isolated runs of at most
  4 bytes (12 in continent, three floats in a row) count as noise;
- shard ais.packed_sheets and egs_outpost_building.packed_sheets: one byte each; up to 2 differing
  bytes count as noise.
Noise is listed with its offsets: when sheets of those kinds were changed on purpose, look closer.
"""
import os, struct, sys

NOISE = {'client/continent.packed_sheets': ('runs', 12), 'client/lmconts.packed': ('runs', 4),
         'shard/ais.packed_sheets': ('count', 2), 'shard/egs_outpost_building.packed_sheets': ('count', 2)}

def container(path):
    data = open(path, 'rb').read()
    if not path.endswith('.packed_sheets'):
        return data
    if data[0:4] not in (b'PKSH', b'HSKP'):
        raise ValueError('%s: no packed sheet header' % path)
    pos = 8
    v = data[pos]; pos += 1
    if v == 0xff:
        pos += 4
    (dep,) = struct.unpack_from('<I', data, pos); pos += 4
    return data[pos + dep:]

def noise(a, b, rule):
    d = [i for i in range(len(a)) if a[i] != b[i]]
    kind, n = rule
    if kind == 'count':
        return len(d) <= n, d
    runs = []
    for i in d:
        if runs and i - runs[-1][1] <= 4:
            runs[-1][1] = i
        else:
            runs.append([i, i])
    return all(e - s < n for s, e in runs), d

def main():
    a, b = sys.argv[1], sys.argv[2]
    bad = 0
    for sub in ('client', 'shard'):
        fa = set(os.listdir(os.path.join(a, sub))) if os.path.isdir(os.path.join(a, sub)) else set()
        fb = set(os.listdir(os.path.join(b, sub))) if os.path.isdir(os.path.join(b, sub)) else set()
        if len(fa) < 20 or len(fb) < 20:
            print('MISSING %s packs (%d and %d files)' % (sub, len(fa), len(fb))); bad += 1; continue
        for f in sorted(fa | fb):
            key = sub + '/' + f
            if f not in fa or f not in fb:
                print('ONLY-%s %s' % ('A' if f in fa else 'B', key)); bad += 1; continue
            ca = container(os.path.join(a, sub, f)); cb = container(os.path.join(b, sub, f))
            if ca == cb:
                print('same    %s (%d bytes)' % (key, len(ca))); continue
            if key in NOISE and len(ca) == len(cb):
                ok, d = noise(ca, cb, NOISE[key])
                if ok:
                    print('noise   %s (%d bytes, %d uninitialized bytes differ at %s)' % (key, len(ca), len(d), ', '.join(str(i) for i in d[:8]) + (' ...' if len(d) > 8 else ''))); continue
            n = next((i for i in range(min(len(ca), len(cb))) if ca[i] != cb[i]), min(len(ca), len(cb)))
            print('DIFFER  %s (%d vs %d bytes, first difference at %d)' % (key, len(ca), len(cb), n)); bad += 1
    ta, tb = os.path.join(a, 'tab', 'visual_slot.tab'), os.path.join(b, 'tab', 'visual_slot.tab')
    if not (os.path.isfile(ta) and os.path.isfile(tb)):
        print('MISSING tab/visual_slot.tab'); bad += 1
    elif open(ta, 'rb').read() != open(tb, 'rb').read():
        print('DIFFER  tab/visual_slot.tab'); bad += 1
    else:
        print('same    tab/visual_slot.tab')
    print('%d difference(s)' % bad)
    sys.exit(1 if bad else 0)

main()
