import struct
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import apk_delta
import release


class ApkDeltaTest(unittest.TestCase):
    def test_release_registration_and_binary_round_trip(self):
        with tempfile.TemporaryDirectory() as name:
            job = Path(name)
            artifacts = job / "artifacts"
            artifacts.mkdir()
            base = job / "base.apk"
            target = artifacts / "target.apk"
            with ZipFile(base, "w") as archive:
                archive.writestr("payload", bytes(range(256)) * 1024)
                archive.writestr("version", "old")
            with ZipFile(target, "w") as archive:
                archive.writestr("version", "new")
                archive.writestr("payload", bytes(range(256)) * 1024)
            previous = dict(schema=1, delta_capable=True, package_name="example.app", version_code=38,
                            version_name="0.19.15", tag_name="v0.19.15", apk_name="base.apk",
                            size=base.stat().st_size, sha256=apk_delta.digest(base))
            current = dict(package_name="example.app", version_code=39, apk_name=target.name,
                           size=target.stat().st_size, sha256=apk_delta.digest(target))
            metadata = job / "previous.json"
            release.write(metadata, previous)
            with patch.object(release, "release_download", side_effect=[metadata.open("rb"), base.open("rb")]):
                release.register_delta(job, "owner/repo", current)
            delta = current["delta"]
            patch_file = artifacts / delta["name"]
            restored = job / "restored.apk"
            apk_delta.apply(base, patch_file, restored, current["size"])
            self.assertEqual(restored.read_bytes(), target.read_bytes())
            self.assertEqual(delta["sha256"], apk_delta.digest(patch_file))
            self.assertIn(delta["sha256"] + "  " + patch_file.name, (artifacts / "SHA256SUMS").read_text())
            self.assertLess(delta["size"], current["size"] // 10)
            patch_file.write_bytes(apk_delta.MAGIC + struct.pack("<BII", 1, current["size"], 1))
            with self.assertRaises(ValueError):
                apk_delta.apply(base, patch_file, restored, current["size"])
