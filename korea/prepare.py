#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Stage SM-G998N files alongside the existing p3s and common vendor trees."""

import argparse
from pathlib import Path
import shutil
import struct
import subprocess
import tarfile
import tempfile

HERE = Path(__file__).resolve().parent
AP = "G998NKSSCHZA9"
NFC = "firmware/nfc/libsn100u_fw.so"
FILES = (
    "etc/floating_feature.xml",
    "firmware/AP_AUDIO_SLSI.bin",
    "firmware/APDV_AUDIO_SLSI.bin",
    "firmware/APVD_AUDIO_SLSI.bin",
    "firmware/SoundBoosterParam.bin",
    "firmware/bt_vendor_rf.xml",
    "firmware/calliope_sram.bin",
    "firmware/dsp_master.bin",
    "firmware/is_rta.bin",
    "firmware/mfc_fw.bin",
    "firmware/NPU.bin",
    "firmware/rxse.bin",
    "firmware/vts.bin",
    "firmware/wifi/nvram.txt_ES32_semco_c0",
    "firmware/wifi/nvram.txt_ES40_semco_c1",
    "firmware/wifi/nvram_ES40_semco_c1",
)


def check_vendor(vendor):
    props = dict(line.split("=", 1) for line in
                 (vendor / "build.prop").read_text().splitlines()
                 if "=" in line and not line.startswith("#"))
    expected = {
        "ro.product.vendor.model": "SM-G998N",
        "ro.product.vendor.device": "p3s",
        "ro.product.vendor.name": "p3sksx",
        "ro.vendor.build.version.incremental": AP,
    }
    for key, value in expected.items():
        if props.get(key) != value:
            raise ValueError(f"Expected {key}={value}, found {props.get(key)!r}")


def read_dtbo(ap):
    if not ap.name.startswith(f"AP_{AP}_"):
        raise ValueError(f"Expected an AP_{AP}_*.tar.md5 archive")
    with tarfile.open(ap, "r:") as archive:
        with archive.extractfile("dtbo.img.lz4") as compressed:
            image = subprocess.run(["lz4", "-dc"], input=compressed.read(),
                                   stdout=subprocess.PIPE, check=True).stdout

    # Keep only the Android DT table. The build adds a new AVB footer.
    magic, size, header, stride, count, offset, _, version = struct.unpack_from(">8I", image)
    if (magic != 0xD7B7AB1E or not count or version not in (0, 1)
            or header != 32 or stride != 32 or offset < header
            or offset + count * stride > size or size > min(len(image), 8388608)):
        raise ValueError("Invalid DTBO table")
    for index in range(count):
        length, start = struct.unpack_from(">II", image, offset + index * stride)
        if not length or start < offset + count * stride or start + length > size:
            raise ValueError(f"Invalid DTBO entry {index}")
    return image[:size]


def prepare(top, vendor, ap):
    check_vendor(vendor)
    dtbo = read_dtbo(ap)
    common = top / "device/samsung/universal2100-common"
    files = list(FILES)
    for tree in (HERE.parent, common):
        for line in (tree / "proprietary-files.txt").read_text().splitlines():
            if line.startswith("vendor/tee/"):
                files.append(line.removeprefix("vendor/").split("|")[0])

    dest = top / "vendor/samsung/p3sks"
    if dest.exists():
        raise FileExistsError(f"Move the previous staging directory aside first: {dest}")
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage = Path(tmp)
        for name in [*files, NFC]:
            src = vendor / name
            if not src.is_file() or not src.stat().st_size:
                raise ValueError(f"Missing or empty stock file: {src}")
            (stage / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, stage / name)

        (stage / "dtbo.img").write_bytes(dtbo)
        shutil.copyfile(HERE / "Android.bp.in", stage / "Android.bp")
        # ota_from_target_files loads a single, self-contained Python module.
        hooks = (common / "releasetools/releasetools.py").read_text()
        (stage / "releasetools.py").write_text(
            hooks + "\n" + (HERE / "assertions.py").read_text())
        (stage / "variant.mk").write_text("".join(
            f"PRODUCT_COPY_FILES += vendor/samsung/p3sks/{name}:$(TARGET_COPY_OUT_VENDOR)/{name}\n"
            for name in files))
        stage.rename(dest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("vendor", type=Path, help="Extracted stock vendor directory")
    parser.add_argument("ap", type=Path, help="Matching stock AP tar.md5")
    args = parser.parse_args()
    try:
        prepare(Path.cwd(), args.vendor, args.ap)
    except (OSError, ValueError, KeyError, struct.error, tarfile.TarError,
            subprocess.CalledProcessError) as error:
        parser.error(str(error))
