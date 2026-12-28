# SPDX-License-Identifier: Apache-2.0
"""Host tests. No proprietary inputs required."""

from io import BytesIO
from pathlib import Path
import runpy
import struct
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import Mock

import prepare


class KoreanProductTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.top = Path(folder.name)
        self.vendor = self.top / "dump/vendor"
        self.dest = self.top / "vendor/samsung/p3sks"
        self.dest.parent.mkdir(parents=True)
        common = self.top / "device/samsung/universal2100-common"
        (common / "releasetools").mkdir(parents=True)
        (common / "releasetools/releasetools.py").write_text(
            "def FullOTA_InstallBegin(info): pass\n")
        (common / "proprietary-files.txt").write_text("vendor/tee/common\n")
        paths = (prepare.HERE.parent / "proprietary-files.txt").read_text().splitlines()
        tees = [p[7:] for p in paths if p.startswith("vendor/tee/")]
        for name in (*prepare.FILES, prepare.NFC, *tees, "tee/common"):
            path = self.vendor / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"test")
        self.props = self.vendor / "build.prop"
        self.props.write_text(
            "ro.product.vendor.model=SM-G998N\n"
            "ro.product.vendor.device=p3s\n"
            "ro.product.vendor.name=p3sksx\n"
            "ro.vendor.build.version.incremental=G998NKSSCHZA9\n")
        self.ap = self.top / "AP_G998NKSSCHZA9_test.tar.md5"
        self.table = struct.pack(">16I", 0xD7B7AB1E, 68, 32, 32, 1, 32, 2048, 0,
                                 4, 64, 0, 0, 0, 0, 0, 0) + b"test"
        self.write_ap(self.table + b"padding")

    def write_ap(self, data):
        compressed = subprocess.check_output(["lz4", "-c"], input=data)
        with tarfile.open(self.ap, "w") as archive:
            entry = tarfile.TarInfo("dtbo.img.lz4")
            entry.size = len(compressed)
            archive.addfile(entry, BytesIO(compressed))

    def stage(self):
        prepare.prepare(self.top, self.vendor, self.ap)

    def test_product_inputs_and_ota_hooks(self):
        self.stage()
        self.assertEqual((self.dest / "dtbo.img").read_bytes(), self.table)
        copies = (self.dest / "variant.mk").read_text()
        for name in (*prepare.FILES, "tee/common"):
            self.assertIn(f"p3sks/{name}:$(TARGET_COPY_OUT_VENDOR)/{name}\n", copies)
        self.assertTrue((self.dest / prepare.NFC).is_file())
        hooks = runpy.run_path(str(self.dest / "releasetools.py"))
        self.assertIn("FullOTA_InstallBegin", hooks)
        for kind in ("FullOTA", "IncrementalOTA"):
            info = Mock()
            hooks[kind + "_Assertions"](info)
            checks = [call.args[0] for call in info.script.AppendExtra.call_args_list]
            self.assertEqual(len(checks), 2)
            self.assertIn('getprop("ro.boot.em.model") == "SM-G998N" || abort(', checks[0])
            self.assertIn('getprop("ro.boot.bootloader") == "G998NKSSCHZA9" || abort(', checks[1])
        with self.assertRaises(FileExistsError):
            self.stage()

    def test_mismatched_vendor(self):
        original = self.props.read_text()
        for token in ("SM-G998N", "p3sksx", "G998NKSSCHZA9"):
            with self.subTest(token=token), self.assertRaises(ValueError):
                self.props.write_text(original.replace(token, "wrong"))
                self.stage()
        self.assertFalse(self.dest.exists())

    def test_nfc_is_an_input_to_the_common_installer(self):
        self.stage()
        bp = (self.dest / "Android.bp").read_text()
        self.assertIn("filegroup {", bp)
        self.assertIn('name: "sn100u_fw_p3sks"', bp)
        self.assertIn(f'srcs: ["{prepare.NFC}"]', bp)
        self.assertNotIn("cc_prebuilt_library_shared", bp)
        self.assertNotIn(prepare.NFC, (self.dest / "variant.mk").read_text())
        device = prepare.HERE.parent
        self.assertNotIn("libsn100u_fw_p3sks", (device / "lineage_p3sks.mk").read_text())
        board = (device / "BoardConfig.mk").read_text()
        korean = board.split("ifeq ($(TARGET_PRODUCT),lineage_p3sks)", 1)[1].split("endif", 1)[0]
        self.assertIn("$(call soong_config_set,universal2100,sn100u_firmware,p3sks)", korean)

    def test_wrong_ap(self):
        self.ap = self.top / "AP_G998BXXSJHZC2_test.tar.md5"
        with self.assertRaisesRegex(ValueError, "Expected an AP_"):
            self.stage()

    def test_truncated_dtbo(self):
        self.write_ap(self.table[:-1])
        with self.assertRaisesRegex(ValueError, "Invalid DTBO"):
            self.stage()
        self.assertFalse(self.dest.exists())

    def test_missing_file_leaves_no_partial_product(self):
        (self.vendor / prepare.NFC).unlink()
        with self.assertRaisesRegex(ValueError, "Missing or empty"):
            self.stage()
        self.assertFalse(self.dest.exists())


if __name__ == "__main__":
    unittest.main()
