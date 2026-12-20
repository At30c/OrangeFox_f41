# OrangeFox_f41 — record

Rules: those of HyOS990 (`AGENTS.md` there). Everything here in English; credit third parties.

- 20/12/2026 — Created at the owner's request (recovery for the Galaxy M21s/F41 port of HyOS990) from OrangeFox_y2s: its
  patches, USB gadget and workflow. Board, boot header, partitions and `twrp.flags` from the TeamWin f41 tree.
  - Left out: TEE files, the `/data` decryption, the slot suffix scripts and the stock `boot` repack of OrangeFox_y2s.
- 20/12/2026 — Facts from the owner's One UI 9 port of this phone (At30c/ShiStockModForSomeLowDevices, `target/m21s`,
  `platform/exynos9611`): the M21s identifies itself as SM-F415F / `f41` (`ro.boot.em.model`); recovery 71106560,
  cache 209715200, prism 1073741824 and optics 34603008 bytes. Its repartitioner grows `super` to 11305 MiB. A bare FDT
  overlay in `dtbo` does not boot (`DT LOAD Fail`): the partition needs the Samsung DT table, which `dtbo.img` here is.
- 20/12/2026 — **First start on the owner's M21s** (SM-F415F, bootloader F415FUBS3CWK2, One UI 9 port, `super` 11305 MiB). Image of run
  50641325908 (SHA-256 `86652d4a…559d`), written with `dd` from TWRP 3.7.1 only to `recovery` (sda13, 71106560 bytes) and read
  back identical; recovery, vbmeta (flags 1), dtbo and boot saved before.
  - Works: start in about 40 s, kernel 4.14.357 with the HyOS990 series, adb as root, MTP gadget, logical partitions of
    `super` mapped, temperature sensors and charging, kernel log collector on CACHE; no kernel warning in dmesg.
  - Expected: `/data` is encrypted and stays closed (`Required key not available`); nothing on it was changed.
  - The USB drops once when the start-up ends and MTP is turned on; it is not a reboot (same boot count).
  - Screen and touch confirmed by the owner, after the panel was blanked by the 2 minute timeout and woken again.
  - Pending: Format Data, installing a ROM, the reboot redirection.
