# Galaxy S21 Ultra SM-G998N bring-up

**Experimental. No Korean build has been verified on hardware.** The international ZIP also accepts the shared `p3s` codename. Do not install it or any SM-G998B firmware on an SM-G998N.

## Reference implementation

[UN1CA PR #694](https://github.com/salvogiangri/UN1CA/pull/694) added Korean variants to the Exynos 2100 family. See the [p3s changes in commit 653461e](https://github.com/salvogiangri/UN1CA/commit/653461ec0129b2c60e3933e119d9e6542efe4a80) and the [3.1.0 release](https://github.com/salvogiangri/UN1CA/releases/tag/3.1.0).

- UN1CA selects firmware and trusted applications at boot. This product selects Korean firmware, Wi-Fi calibration, NFC, floating features and TEE files at build time. It shares the remaining p3s libraries and the Exynos 2100 kernel.
- UN1CA patches Samsung’s default SIM count. Our open-source Samsung service already defaults to one slot. The product sets the vendor slot count to one and clears the common framework overlay for a second, embedded SIM.
- The reference includes bootloader and modem updates. Our OTA leaves those partitions alone. The baseline is KOO/OKR, AP and BL `G998NKSSCHZA9`, CP `G998NKOSCHZA5`. Both OTA types require recovery to report `ro.boot.em.model=SM-G998N` and `ro.boot.bootloader=G998NKSSCHZA9`. Missing values also abort. **Check the CP separately** because recovery may lack baseband properties. Do not downgrade or bypass a failed check.

## Build from the Android source root

Start with the [cnb-q2 build tree](https://github.com/akshaynexus/evolutionx-p3s) including both existing vendor repositories. Supply an extracted vendor directory and its original Korean AP archive from the same stock release. The helper checks stock properties, the AP filename and DTBO structure. It cannot authenticate a dump or prove the overlays work with our kernel.

Use Python 3.9+ and `lz4`. Keep a separate output directory because both targets use `PRODUCT_DEVICE=p3s`.

```bash
python3 -B device/samsung/p3s/korea/test_variant.py
python3 device/samsung/p3s/korea/prepare.py \
    /path/to/dump/vendor /path/to/AP_G998NKSSCHZA9_*.tar.md5
export OUT_DIR=out-p3sks
source build/envsetup.sh
lunch lineage_p3sks-cp4a-userdebug
m evolution recoveryimage
```

The helper stages private inputs in `vendor/samsung/p3sks`. Keep that directory local. Move it aside and run preparation again after changing firmware, proprietary file lists or OTA hooks. The generated OTA module includes the common partition handling and the Korean assertions.

The common device tree owns the single `vendor/lib64/libsn100u_fw.so` install rule. The Korean product selects the staged firmware through a Soong filegroup. Sync the device and vendor trees together. For an older staging directory with the same firmware, update the generated `vendor/samsung/p3sks/Android.bp` from `device/samsung/p3s/korea/Android.bp.in` after checking for local edits.

## Before distributing a build

1. Review the final OTA script for both checks before any writes. Verify the stock DTBO entries apply to the built base DTB and the phone’s board revision. Test the Korean recovery and confirm both boot properties there.
2. Confirm boot with SELinux enforcing, encrypted data access, cold reboot, fingerprint enrollment and unlock with AOD. Check the installed NFC library and TEE files against the Korean dump.
3. Verify one SIM slot, baseband, registration, calls in both directions, SMS, mobile data and IMS on a Korean carrier. Check Wi-Fi, Bluetooth, NFC, audio, cameras and S Pen separately.
