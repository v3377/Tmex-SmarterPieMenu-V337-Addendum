"""List input-related identifiers in Sims 4 DBPF Scaleform resources, read-only."""
import argparse
from collections import defaultdict
from pathlib import Path
import re
import struct
import zlib
import sys

GFX = 0x62ECC59A
INPUT = re.compile(r'shift|modcontrol|modalt|ctrlkey|altkey|key(?:board)?state|key(?:held|pressed|isdown)|(?:is|get|query)(?:mouse|key|modifier|button)|modifier(?:key|state)|inputstate|mousebutton|mousecommand|worldpick', re.I)


def resources(f):
    header = struct.unpack('<24I', f.read(96))
    if header[0] != 0x46504244 or header[1] != 2:
        raise ValueError('Expected DBPF 2.x')
    f.seek(header[16] or header[10])
    index = f.read(header[11])
    pos = 0

    def word():
        nonlocal pos
        value, = struct.unpack_from('<I', index, pos)
        pos += 4
        return value

    flags = word()
    if flags & ~7:
        raise ValueError(f'Unsupported index flags {flags:#x}')
    common = [word() if flags & bit else None for bit in (1, 2, 4)]
    for _ in range(header[9]):
        kind, group, high = (word() if v is None else v for v in common)
        low, offset, packed, size = word(), word(), word(), word()
        compression = word() & 65535 if packed >> 31 else 0
        if kind != GFX or compression == 0xffe0:
            continue
        key = f'{group:08X}-{high:08X}{low:08X}'
        f.seek(offset)
        block = f.read(packed & 0x7fffffff)
        if compression == 0x5a42:
            block = zlib.decompress(block)
        elif compression:
            print(f'Skipped {key}: compression {compression:#x}', file=sys.stderr)
            continue
        if len(block) != size:
            raise ValueError(f'Size mismatch for {key}')
        if block[:3] in (b'CFX', b'CWS'):
            block = block[:8] + zlib.decompress(block[8:])
        yield key, block


def scan(path):
    hits = defaultdict(set)
    count = 0
    with path.open('rb') as f:
        for key, block in resources(f):
            count += 1
            # A string hit is a lead only. Verify usage in decompiled code.
            for token in set(re.findall(rb'[A-Za-z_$][A-Za-z0-9_$]{3,100}', block)):
                name = token.decode('ascii')
                if INPUT.search(name):
                    hits[name].add(key)
    print(f'{count} movies, {len(hits)} matching identifiers')
    for name in sorted(hits, key=str.lower):
        print(name, len(hits[name]), *sorted(hits[name]))


def export_abc(path, out):
    """Stream ActionScript bytecode tags without extracting full movies to disk."""
    movies = 0
    with path.open('rb') as f:
        for key, block in resources(f):
            if block[:3] not in (b'GFX', b'FWS', b'CFX', b'CWS'):
                raise ValueError(f'Unexpected movie signature for {key}')
            # Skip the RECT bit field, frame rate and frame count.
            pos = 12 + (5 + 4 * (block[8] >> 3) + 7) // 8
            while pos + 2 <= len(block):
                header, = struct.unpack_from('<H', block, pos)
                pos += 2
                length = header & 63
                if length == 63:
                    length, = struct.unpack_from('<I', block, pos)
                    pos += 4
                end = pos + length
                if end > len(block):
                    raise ValueError(f'Truncated tag in {key}')
                tag = header >> 6
                if tag in (72, 82):
                    start = block.index(0, pos + 4, end) + 1 if tag == 82 else pos
                    if start >= end:
                        raise ValueError(f'Empty ABC tag in {key}')
                    label = key.encode('ascii')
                    out.write(struct.pack('>IH', end - start, len(label)) + label)
                    out.write(block[start:end])
                pos = end
                if tag == 0:
                    break
            movies += 1
    out.write(bytes(4))
    print(f'{movies} movies', file=sys.stderr)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('package', type=Path)
    parser.add_argument('--abc', action='store_true', help='stream binary input for InspectInput.java')
    args = parser.parse_args()
    if args.abc:
        export_abc(args.package, sys.stdout.buffer)
    else:
        scan(args.package)
