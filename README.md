# OrangeFox for the Galaxy F41 and M21s (Exynos 9611) — HyOS990

OrangeFox Recovery (`fox_12.1`) for the Samsung Galaxy F41 (SM-F415F, `f41`) and its Brazilian version, the Galaxy
M21s (SM-M217F), for the first boots of the [HyOS990](https://github.com/At30c/HyOS990) port on Exynos 9611.

**Never run on a phone yet. Do not flash it unless you are testing with the project.** That the M21s starts with the
F41 device tree is what its community reports; it was not checked here.

- **Kernel:** LineageOS 24.0 4.14 (Parbindar7) with the HyOS990 series, built by HyOS990
  (`scripts/exynos9611_kernel.sh`): `device/samsung/f41/prebuilt/` (`origin.txt`, `SHA256SUMS`).
- **Format Data:** F2FS with project quota and casefold, as Android 17 needs (from
  [OrangeFox_y2s](https://github.com/At30c/OrangeFox_y2s)).
- **No decryption:** an encrypted `/data` does not open; Format Data works. It needs the TEE files of this phone.
- **Partitions:** logical partitions without a slot suffix (LineageOS). The HyOS990 A/B names come later.

Built only on GitHub Actions (`.github/workflows/build.yml`); the images are artifacts of the run.

## Credits

- [OrangeFox Recovery](https://orangefox.download/) and [TeamWin](https://twrp.me/); the F41 values and `twrp.flags` come from
  [TeamWin/android_device_samsung_f41](https://github.com/TeamWin/android_device_samsung_f41) (Apache-2.0).
- Kernel and LineageOS trees for Exynos 9611: Parbindar7 and the Exynos9611Development contributors.
