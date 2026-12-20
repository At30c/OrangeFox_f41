# OrangeFox_f41 — record

Rules: those of HyOS990 (`AGENTS.md` there). Everything here in English; credit third parties.

- 20/12/2026 — Created at the owner's request (recovery for the Galaxy M21s/F41 port of HyOS990) from OrangeFox_y2s: its
  patches, USB gadget and workflow. Board, boot header, partitions and `twrp.flags` from the TeamWin f41 tree.
  - Left out: TEE files, the `/data` decryption, the slot suffix scripts and the stock `boot` repack of OrangeFox_y2s.
- 20/12/2026 — Facts from the owner's One UI 9 port of this phone (At30c/ShiStockModForSomeLowDevices, `target/m21s`,
  `platform/exynos9611`): the M21s identifies itself as SM-F415F / `f41` (`ro.boot.em.model`); recovery 71106560,
  cache 209715200, prism 1073741824 and optics 34603008 bytes. Its repartitioner grows `super` to 11305 MiB. A bare FDT
  overlay in `dtbo` does not boot (`DT LOAD Fail`): the partition needs the Samsung DT table, which `dtbo.img` here is.
