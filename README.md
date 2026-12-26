# Android Device Tree for Samsung Galaxy S21 Ultra 5G Exynos (`p3s`)

Device tree for **SM-G998B / SM-G998B/DS** (`p3s`, Exynos 2100 / `universal2100`) targeting **Evolution X 12.6 (Android 17 QPR2, `cnb-q2` / `cp4a`)** on stock firmware base **`G998BXXSJHZC2`** (bootloader bit `J`).

> **SM-G998N (Korea)** has an [experimental build target](korea/README.md). It has no verified release. Do not flash the SM-G998B ZIP or firmware on it.

## Hardware & Status (SM-G998B only)

The results below are from Evolution X 12.5 (`cnb`). QPR2 still needs a full build, VINTF checks and on-device testing.

- **Display:** 6.8" Dynamic AMOLED 2X WQHD+ (`1440x3200`, 560 dpi, adaptive 48/60/96/120 Hz, AoD) — verified working
- **SoC / GPU:** Exynos 2100 / Mali-G78 MP14 (Vulkan RenderEngine, Codec2 AIDL) — verified working
- **Fingerprint:** Qualcomm QBT2608 ultrasonic UDFPS (enrollment, lockscreen, AoD, cold-reboot persistence, Direct Boot) — verified working under **Enforcing SELinux**
- **Cameras:** All 5 physical lenses (`0` Main 1x, `1` Front, `2` Ultrawide 0.6x, `50` 3x Telephoto, `52` 10x Periscope Telephoto) + VL53L5 laser AF + OIS — all 6 camera devices verified live
- **Audio:** AKG dual speakers (CS35L40 + ABOX + SoundBoosterPlus + Dolby Atmos) — verified working
- **Connectivity:** Dual SIM + eSIM slot, open-source VoLTE/VoWiFi (`PhhIms` + `Iwlan` + `QNS`), Wi-Fi 6E, BT 5.2, NFC/eSE, GPS/GNSS — Wi-Fi/SIM/IMS binding verified; live VoLTE call audio, BT audio, NFC tap, GPS lock, and S Pen hover/pressure pending end-to-end testing
- **Not supported:** UWB (`NXP SR100T` userspace HAL) and One UI-proprietary features

See [`docs/HARDWARE_STATUS.md`](https://github.com/akshaynexus/evolutionx-p3s/blob/main/docs/HARDWARE_STATUS.md) for the full subsystem verification matrix.

## Build QPR2

Use the [p3s build scripts](https://github.com/akshaynexus/evolutionx-p3s) with QPR2 support in a separate source tree. From the scripts repository, run

```bash
export EVO_BRANCH=cnb-q2
./scripts/sync.sh
./scripts/apply-patches.sh
./scripts/build.sh all
```

The scripts install the pinned p3s manifest, initialize the PhhIms submodules, apply the disabled physical SIM fix and select `lineage_p3s-cp4a-userdebug`. The QPR2 framework already includes the Gboard window manager fix.

For manual builds, install the QPR2 local manifests before syncing. The Samsung forks track `cnb-q2`. External SLSI HALs use `lineage-24.0`, and PhhIms uses `main`. After patching, run `source build/envsetup.sh`, `lunch lineage_p3s-cp4a-userdebug` and `m evolution`.

## Credits

- **[sino-Git379](https://github.com/sino-Git379/android_device_samsung_p3s)** — Original Galaxy S21 Ultra (`p3s`) device tree
- **[exy2100](https://github.com/exy2100)** (`universal2100-common`, `o1s`, `hardware_samsung`, `slsi_sepolicy`, `exynos`) — Exynos 2100 platform base trees and fixes
- **[Macktherealonereally](https://github.com/exy2100/android_device_samsung_universal2100-common/pulls)** — Upstream `exy2100` PRs (NFC eSE, Wi-Fi regdomain, sepolicy, 60 fps camera/Aperture, AoD brightness, brightness ramp, SBWC disable, fingerprint CBGE retry, ChargingControl fix)
- **[mst8981](https://github.com/exy2100/android_hardware_samsung_slsi-linaro_exynos/commit/92e2a5380c42e68f0bd9dfba613ef7c504b8afd1)** — Exynos EPIC AIDL implementation
- **[Atakan](https://github.com/exy2100/android_device_samsung_slsi_sepolicy/commit/776eaec37c8306245d3543704159ab8f2776f6ef)** — `system_app` `sysfs_fingerprint` SELinux fix
- **[jonte1809](https://github.com/jonte1809/lineage24-p3s)** — Android 17 / LineageOS 24.0 `p3s` forward-port fixes
- **[FlopKernel-Series](https://github.com/FlopKernel-Series/flop_exynos2100_kernel)** — FloppyKernel `5.4.305` for Exynos 2100
- **[krazey](https://github.com/krazey/ims)** — Open-source `PhhIms` VoLTE/VoWiFi stack
- **LineageOS** & **Evolution X**
