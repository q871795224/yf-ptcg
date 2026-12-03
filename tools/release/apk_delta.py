"""Build a streaming patch that reconstructs the exact signed target APK."""
import hashlib
import struct
from zipfile import ZipFile

MAGIC = b"YFAPKD1\0"
RECORD = struct.Struct("<BII")
CHUNK = 1024 * 1024


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def transfer(source, target, offset, length):
    source.seek(offset)
    while length:
        data = source.read(min(CHUNK, length))
        if not data:
            raise ValueError("truncated patch input")
        target.write(data)
        length -= len(data)


def equal_ranges(base, target, old_offset, new_offset, length):
    base.seek(old_offset)
    target.seek(new_offset)
    while length:
        count = min(CHUNK, length)
        old = base.read(count)
        if len(old) != count or old != target.read(count):
            return False
        length -= count
    return True


def entries(archive, stream):
    for info in sorted(archive.infolist(), key=lambda entry: entry.header_offset):
        stream.seek(info.header_offset)
        header = stream.read(30)
        if header[:4] != b"PK\x03\x04" or len(header) != 30:
            raise ValueError("invalid ZIP local header")
        name_size, extra_size = struct.unpack_from("<HH", header, 26)
        yield info.filename, info.header_offset + 30 + name_size + extra_size, info.compress_size


def build(base, target, patch):
    with (ZipFile(base) as base_zip, ZipFile(target) as target_zip,
          base.open("rb") as old, target.open("rb") as new, patch.open("wb") as out):
        old_entries = {name: (offset, size) for name, offset, size in entries(base_zip, old)}
        out.write(MAGIC)
        cursor = 0
        for name, offset, size in entries(target_zip, new):
            previous = old_entries.get(name)
            if not size or previous is None or previous[1] != size:
                continue
            if offset < cursor or not equal_ranges(old, new, previous[0], offset, size):
                continue
            if offset > cursor:
                out.write(RECORD.pack(0, 0, offset - cursor))
                transfer(new, out, cursor, offset - cursor)
            out.write(RECORD.pack(1, previous[0], size))
            cursor = offset + size
        remaining = target.stat().st_size - cursor
        if remaining:
            out.write(RECORD.pack(0, 0, remaining))
            transfer(new, out, cursor, remaining)


def apply(base, patch, target, size):
    base_size = base.stat().st_size
    with base.open("rb") as old, patch.open("rb") as delta, target.open("wb") as out:
        if delta.read(len(MAGIC)) != MAGIC:
            raise ValueError("invalid patch header")
        while header := delta.read(RECORD.size):
            if len(header) != RECORD.size:
                raise ValueError("truncated patch record")
            kind, offset, length = RECORD.unpack(header)
            if not length or length > size - out.tell():
                raise ValueError("patch exceeds expected output size")
            if kind == 1 and offset + length <= base_size:
                transfer(old, out, offset, length)
            elif kind == 0 and offset == 0 and delta.tell() + length <= patch.stat().st_size:
                transfer(delta, out, delta.tell(), length)
            else:
                raise ValueError("invalid patch record")
        if out.tell() != size:
            raise ValueError("incorrect patched output size")


def attach(base, previous, target, manifest, artifacts):
    """Return optional manifest fields after reconstructing and hashing the target."""
    if base.stat().st_size != previous["size"] or digest(base) != previous["sha256"]:
        raise ValueError("previous APK does not match its manifest")
    if target.stat().st_size != manifest["size"] or digest(target) != manifest["sha256"]:
        raise ValueError("target APK does not match its manifest")
    name = f"update-{previous['version_code']}-{manifest['version_code']}.apkd"
    patch = artifacts / name
    restored = artifacts.parent / (name + ".restored")
    try:
        build(base, target, patch)
        size = patch.stat().st_size
        if size * 5 > manifest["size"] * 4:
            patch.unlink()
            return None
        apply(base, patch, restored, manifest["size"])
        if digest(restored) != manifest["sha256"]:
            raise ValueError("reconstructed APK does not match the signed target")
        return {"format": "yf-apkd-1", "name": name, "size": size, "sha256": digest(patch),
                "base_version_code": previous["version_code"], "base_size": previous["size"],
                "base_sha256": previous["sha256"]}
    except Exception:
        patch.unlink(missing_ok=True)
        raise
    finally:
        restored.unlink(missing_ok=True)
