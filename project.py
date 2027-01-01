"""Extract and rebuild the supplied Smarter Pie Menu v2.0 package."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import zipfile
import zlib

ROOT = Path(__file__).resolve().parent
NAME = 'Tmex-SmarterPieMenu-V337-Addendum.package'
PACKAGE = ROOT.parent / "TwistedMexi's Smarter Pie Menu v2.0 Official" / "Tmex-SmarterPieMenu.package"
ORIGINAL = '1a6f66323a5e96fc9896428a7a6a9e792576402c1f9748aeaa361934f69b37c3'
FFDEC = 'f9ae9be3a88d821b18ba26eec6c552ddd1e6fbb7943b9af833379d1bcbdebc20'
SRC = ROOT / 'src/scripts'
BASE = ROOT / 'baseline'
TEXTURE = ROOT / 'assets/piemenu_I1.dds'
ENTRY = struct.Struct('<7I2H')


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def ffdec(*args):
    archive = ROOT / 'tools/ffdec.zip'
    require(digest(archive.read_bytes()) == FFDEC, 'Unexpected FFDec archive')
    folder = ROOT / 'tools/ffdec'
    jar = folder / 'ffdec.jar'
    if not jar.exists():
        with zipfile.ZipFile(archive) as z:
            z.extractall(folder)
    subprocess.run(['java', '-jar', str(jar), '-onerror', 'abort', *map(str, args)], check=True)


def unpack(blob):
    header = struct.unpack_from('<24I', blob)
    offset = header[16]
    require(blob[:4] == b'DBPF' and header[9] == 2 and header[11] == 68
            and offset + 68 == len(blob) and blob[offset:offset+4] == bytes(4),
            'Unexpected DBPF layout')
    entries, resources = [], []
    cursor = 96
    for i, magic in enumerate([b'DDS ', b'GFX']):
        entry = list(ENTRY.unpack_from(blob, offset + 4 + 32*i))
        size = entry[5] & 0x7fffffff
        require(entry[4] == cursor and entry[7:] == [0x5a42, 1], 'Unexpected index entry')
        data = zlib.decompress(blob[cursor:cursor+size])
        require(len(data) == entry[6] and data.startswith(magic), 'Invalid resource')
        entries.append(entry)
        resources.append(data)
        cursor += size
    require(cursor == offset and struct.unpack_from('<I', resources[1], 4)[0] == len(resources[1]),
            'Invalid payload length')
    return entries, resources


def repack(original, updated):
    entries, old = unpack(original)
    result = bytearray(original[:96])
    for entry, before, after in zip(entries, old, updated):
        start, size = entry[4], entry[5] & 0x7fffffff
        block = original[start:start+size] if before == after else zlib.compress(after, 9)
        entry[4:7] = [len(result), len(block) | 0x80000000, len(after)]
        result.extend(block)
    struct.pack_into('<I', result, 64, len(result))
    result.extend(bytes(4))
    for entry in entries:
        result.extend(ENTRY.pack(*entry))
    return bytes(result)


def hashes(folder):
    return {p.relative_to(folder).as_posix(): digest(p.read_bytes().replace(b'\r\n', b'\n'))
            for p in sorted(folder.rglob('*.as'))}


def extract(package):
    require(not any(p.exists() for p in (SRC, BASE, TEXTURE)), 'Extraction would overwrite project files')
    _, (dds, gfx) = unpack(package)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        movie = work / 'piemenu.gfx'
        movie.write_bytes(gfx)
        ffdec('-export', 'script', work / 'src', movie)
        scripts = work / 'src/scripts'
        index = hashes(scripts)
        require(len(index) == 618, 'Incomplete script export')
        BASE.mkdir()
        (BASE / 'piemenu.gfx').write_bytes(gfx)
        (BASE / 'scripts.json').write_text(json.dumps(index, indent=2), encoding='utf8')
        TEXTURE.parent.mkdir(exist_ok=True)
        TEXTURE.write_bytes(dds)
        shutil.copytree(scripts, SRC)


def build(package, test):
    entries, (dds, gfx) = unpack(package)
    index = json.loads((BASE / 'scripts.json').read_text(encoding='utf8'))
    current = hashes(SRC)
    require(index.keys() == current.keys(), 'Added or removed scripts are unsupported')
    changed = [key for key in index if index[key] != current[key]]
    texture = TEXTURE.read_bytes()
    require(len(texture) == len(dds) and texture[:128] == dds[:128], 'Keep original DDS format and dimensions')
    require(repack(package, [dds, gfx]) == package, 'Unmodified rebuild differs')
    main = 'widgets/Gameplay/PieMenu/PieMenuMain.as'
    if test:
        require(not changed and texture == dds, 'Run smoke test on a pristine extraction')
        changed = [main]
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        if changed:
            for name in changed:
                dest = work / 'edits' / name
                dest.parent.mkdir(parents=True, exist_ok=True)
                data = (SRC / name).read_bytes()
                if test:
                    data = data.replace(b'Search for...', b'Test search...')
                dest.write_bytes(data)
            movie = work / 'piemenu.gfx'
            movie.write_bytes(gfx)
            ffdec('-importScript', movie, work / 'edited.gfx', work / 'edits')
            edited = (work / 'edited.gfx').read_bytes()
            require(edited != gfx, 'No changes imported')
            gfx = edited
        result = repack(package, [texture, gfx])
        new_entries, payloads = unpack(result)
        require(payloads == [texture, gfx] and all(a[:4] == b[:4] for a,b in zip(entries,new_entries)),
                'Package verification failed')
        if changed:
            check = work / 'check.gfx'
            check.write_bytes(payloads[1])
            classes = ','.join(key[:-3].replace('/', '.') for key in changed)
            ffdec('-selectclass', classes, '-export', 'script', work / 'review', check)
            review = work / 'review/scripts'
            require(set(hashes(review)) == set(changed), 'Could not read back changed classes')
            if test:
                require(b'Test search...' in (review / main).read_bytes(), 'Prompt missing')
                print('Passed byte-identical rebuild and edited prompt readback')
                return
            shutil.copytree(review, ROOT / 'build/review', dirs_exist_ok=True)
    out = ROOT / 'dist' / NAME
    out.parent.mkdir(exist_ok=True)
    out.write_bytes(result)
    print(out, digest(result), 'changed scripts:', len(changed))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['extract', 'build', 'test'])
    args = parser.parse_args()
    original = PACKAGE.read_bytes()
    require(digest(original) == ORIGINAL, 'Expected the original v2.0 package')
    if args.action == 'extract':
        extract(original)
    else:
        build(original, args.action == 'test')
