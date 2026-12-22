# OrangeFox for the Galaxy F41 and M21s (Exynos 9611) — HyOS990

OrangeFox Recovery (`fox_12.1`) for the Samsung Galaxy F41 (SM-F415F, `f41`) and the Galaxy M21s, the same phone
sold in Brazil (also SM-F415F, ZTO), for the first boots of the [HyOS990](https://github.com/At30c/HyOS990) port on Exynos 9611.

**First start on an M21s on 20/12/2026 (it boots, adb works). Early test build: do not flash it unless you are testing with
the project.**

- **Kernel:** LineageOS 24.0 4.14 (Parbindar7) with the HyOS990 series, built by HyOS990
  (`scripts/exynos9611_kernel.sh`): `device/samsung/f41/prebuilt/` (`origin.txt`, `SHA256SUMS`).
- **Format Data:** F2FS with project quota and casefold, as Android 17 needs (from
  [OrangeFox_y2s](https://github.com/At30c/OrangeFox_y2s)).
- **Decryption** (since 22/12/2026, tested on an M21s): the HyOS990 `/data` (FBE v2 + metadata encryption of the
  LineageOS f41 vendor), with the TEEGRIS keymaster and a HIDL gatekeeper for a PIN, as in OrangeFox_y2s. The PIN can
  also be given over adb: `adb shell twrp decrypt <PIN>`.
  `scripts/import_tee.sh` copies the TEE files from a HyOS990 checkout next to this one.
- **A/B slots** (since 22/12/2026): the recovery reads the HyOS990 slot table in `misc` and mounts the partitions of the
  right slot (`system_a` or `system_b`...): the last booted slot when it is confirmed, otherwise the confirmed one, so
  after an update that did not finish booting it shows the old, working system. From the OrangeFox terminal or adb:

  ```sh
  hyos_slot                  # both slots, the next boot and the slot the recovery uses
  hyos_slot set-active _a    # boot _a next (priority 15, 6 tries)
  hyos_slot unbootable _b    # _b never boots (refused if _a cannot boot either)
  ```

  `scripts/build_helpers.sh` builds `hyos_slot` and `hyos_fscrypt_keyring` with the NDK of HyOS990.

Built only on GitHub Actions (`.github/workflows/build.yml`); the images are artifacts of the run. The compressed
ramdisk must stay at or below 16 MiB (S-Boot writes the device tree right after it; the workflow checks it), so this
recovery has no nano or NTFS-3G.

**fastbootd** (since 22/12/2026, to be confirmed on the device): `adb reboot fastboot` (or Reboot → Fastboot) starts the
recovery in fastbootd mode with the AOSP boot control HAL, so `fastboot getvar current-slot`, `fastboot set_active a|b`
and flashing logical partitions use the HyOS990 slots (the slot the recovery uses, see A/B slots above).

## Credits

- [OrangeFox Recovery](https://orangefox.download/) and [TeamWin](https://twrp.me/); the F41 values and `twrp.flags` come from
  [TeamWin/android_device_samsung_f41](https://github.com/TeamWin/android_device_samsung_f41) (Apache-2.0).
- Kernel and LineageOS trees for Exynos 9611: Parbindar7 and the Exynos9611Development contributors.
