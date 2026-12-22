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
- 22/12/2026 — **Decryption and A/B slots** (owner: "corrigir o recovery para conseguir ler a data e para ele identificar as
  partições A/B", after the first HyOS990 VABC OTA on the M21s left slot `_b` in a loop with no way to read `/data` or
  change the slot from the recovery; HyOS990 `devices/f41/AGENTS.md`). Ported from OrangeFox_y2s. Not built or tested yet.
  - Decryption: `BoardConfig.mk` crypto flags (`TW_INCLUDE_CRYPTO`, `_FBE`, `TW_INCLUDE_FBE_METADATA_DECRYPT`,
    `TW_USE_FSCRYPT_POLICY := 2`); `/data` in `recovery.fstab` with the flags of the vendor `fstab.exynos9611`; the three
    `ro.crypto.*` values in `vendor.prop` (`metadata_init_delete_all_keys` left out on purpose). New `scripts/import_tee.sh`
    copies from the LineageOS f41 vendor extracted by HyOS990 (`lineage-24.0-20261024-UNOFFICIAL-f41`): tzdaemon,
    tzts_daemon, the Samsung keymaster 4.0 (no StrongBox on this phone), the 27 vendor libraries of their DT_NEEDED
    closure (`libcrypto-tm`, `libiwt`, `libshim_crypto` instead of the S20+ `libcrypto-v33`), the TAs root 010081/020081,
    SKM, SKPM, KEYMST, GATEKE and the three TA drivers (the ICCC one, `\0STST\x0b`, is a driver here) and the vendor
    `ueventd.rc` (`/dev/tzdev` 0666); plus the HIDL 1.0 gatekeeper of HyOS990 `scripts/gatekeeper_build.sh f41 --output
    out/gatekeeper/f41` (SHA-256 `c16de828…`, linked against the f41 vendor), installed under the LineageOS path because
    TEEGRIS authenticates the client by it. 41 files, 9,126,134 bytes (`vendor/TEE-SHA256SUMS`, `TEE-ORIGIN`).
    `init.recovery.exynos9611.rc`: `efs` mount, TEE directories, tzdaemon on post-fs, then property triggers for tzts,
    the keymaster and the gatekeeper (no `wait_for_prop`); `src/fscrypt_keyring` (the "fscrypt" session keyring the TWRP
    vold needs) by `exec` on `fs`. VINTF: `vendor/etc/vintf/manifest.xml` (keymaster 4.0 default, gatekeeper 1.0) and the
    framework manifest of OrangeFox_y2s.
  - Header: 17.0.0 and `PLATFORM_SECURITY_PATCH` 2026-11-01 kept. Read on the M21s: boot header 17.0.0/2026-10, system
    `ro.build.version.security_patch` 2026-11-01, recovery 17.0.0/2026-11. Equal or higher than the key is safe (a
    higher level makes TWRP upgrade the key blob on its copy in `/tmp`); lower is refused.
  - A/B: new `src/hyos_slot/hyos_slot.c` (`system/bin/hyos_slot`): reads and changes the `bootloader_control` at offset
    2048 of `misc` that the HyOS990 kernel (9611 patch `0001`) uses; `status`, `recovery-slot`, `set-active` (as
    libboot_control: priority 15, 6 tries, the other slot below 15), `unbootable` (refused when the other slot cannot
    boot, unless `--force`), `--misc FILE`. Only the slot bytes and the CRC change. `recovery-slot`: the last booted slot
    when confirmed, else the confirmed slot with the highest priority, else the last booted, else the next boot.
    `system/bin/hyos_slot_suffix.sh` (on `fs`) sets `ro.boot.slot_suffix` and `hyos.recovery.slot` to it, logs it to
    kmsg and, for `_b`, rewrites the `_a` names of `recovery.fstab` and `twrp.flags`; on `orangefox.postinit.status=1`
    it deletes `ro.boot.slot_suffix` again (ROM ZIPs name `system_a`; OrangeFox_y2s). `recovery.fstab` now names the
    eight HyOS990 logical partitions of slot `_a` (was the bare LineageOS names, which no longer exist after the
    HyOS990 install), `twrp.flags` the `_a` mapper devices (TWRP takes the block device from it), plus `system_ext`.
    `scripts/build_helpers.sh` builds both helpers with the HyOS990 NDK r25c (`hyos_slot` `bccf9f40…`,
    `hyos_fscrypt_keyring` `e898aaba…`).
  - Checks: `hyos_slot` host test (gcc, `-Werror`) on copies of the M21s misc backup of 21/12: the state before that
    day's change gives next boot `_b` and recovery `_a`; `unbootable _b` and `set-active _a` change only the 32 table
    bytes, CRCs equal to an independent Perl decoder; no-bootable-slot and invalid-table writes refused. On the M21s (read
    only): the NDK build reads the real table (`_a` active and confirmed, CRC `d73fd87c`), and the phone's toybox `sed`
    turns the 13 fstab and 10 flags lines to `_b` and nothing else (also checked with GNU diff).
  - Not done: OrangeFox_y2s keeps its fixed `_a` names (could take the same tool).
- 22/12/2026 — **That build (run 51005076472, commit `2223ab6`, image `d4c5c9b6…`) looped on the Samsung splash.** Written to
  `recovery` from the system (root `dd`, read back equal; owner's approval), then `adb reboot recovery`: no adb, the phone
  restarted on the splash. Previous recovery (`86652d4a…`, run 50641325908) saved before in HyOS990
  `out/flash/f41/recovery-backup-20261222.img`; the owner wrote it back with Odin from Download mode (`.tar` of it in the same
  folder) and it started.
  - Cause, from the logs of that recovery (pstore `dmesg-ramoops-0`, `last_kmsg`, HyOS990 CACHE slots): S-Boot printed
    `kernel size = 0x24be800, ramdisk size = 0x10a0000` and `Updating device tree @0x8a000000`; the ramdisk is loaded at
    `0x89000000` (`linux,initrd-start`), so anything past 16 MiB is overwritten by the device tree. The new ramdisk had
    17,432,248 bytes (the working one 12,923,424): the kernel logged `rootfs image is not initramfs (XZ-compressed data is
    corrupt)`, went on without it and panicked at 7.6 s in `gpu_dvfs_get_step` from `exynos_gpu_cooling_init` (the Mali probe
    had not run yet; NULL + 0x18), before any userspace, so the CACHE collector never ran for those boots.
  - Fix: no nano (`TW_EXCLUDE_NANO`, `FOX_EXCLUDE_NANO_EDITOR`), no bash (`TW_EXCLUDE_BASH`, `FOX_BUILD_BASH=0`), no NTFS-3G
    and no fastbootd (also unsafe here: without a boot control HAL it only sees metadata slot 0). Measured on that ramdisk
    (each removed alone, same xz settings): nano 350 KB, bash 375 KB, NTFS-3G 148 KB, fastbootd 90 KB; also measured but kept:
    the SKPM TA 71 KB and the unused `libclang_rt.ubsan_standalone` 186 KB (added unconditionally by the OrangeFox prebuilt
    makefile). The workflow now reads the ramdisk size from the boot header and fails above 16,777,216 bytes (checked: the
    failed image gives 17,432,248, the working one 12,923,424).
- 22/12/2026 — **Decryption and slots work on the M21s.** Run 51012879804 (commit `6cce8f5`): ramdisk 16,382,132 bytes (395 KB
  below the limit), header 17.0.0/2026-11, AVB verified, same kernel, TEE files equal to `TEE-SHA256SUMS`. Correction to the
  entry above: only nano and NTFS-3G left the ramdisk; OrangeFox still copies a prebuilt `sbin/bash` and the TWRP base still
  builds `system/bin/fastbootd` (dynamic partitions). Written from the previous recovery (root `dd`, read back `ddfd86b4…`;
  owner's approval), then `adb reboot recovery`:
  - starts normally; `hyos.recovery.slot=_a` from the misc table (`_a` confirmed, `_b` unbootable), the eight `_a` logical
    partitions mapped, `ro.boot.slot_suffix` deleted after `orangefox.postinit.status=1` (exec exited 0);
  - tzdaemon and tzts Ready, keymaster, gatekeeper and keystore2 running; "Successfully decrypted metadata encrypted data
    partition with new block device: '/dev/block/dm-8'", "password type: PIN", user 0 locked until the PIN;
  - the PIN given with `adb shell twrp decrypt <PIN>` (the owner's request): "User 0 Decrypted Successfully", `/sdcard`
    lists DCIM, Download, MIUI... with their real names;
  - `twrp mount /system_root` and `/vendor` mount `system_a` and `vendor_a` (EROFS; `ro.hyos.version=0.3.3`). At start-up
    TWRP logged "Failed to mount '/vendor' (Permission denied)" and "Unable to parse vendor fstab"; the decryption used the
    `recovery.fstab` flags and the later mounts work. Not investigated.
  - The keymaster logged its ICCC root of trust (`os_patchlevel 427`, boot and vendor 0), the bootloader info (202611,
    20261101, 20190101) and "swd_configure: invalid os_version or os_patchlevel"; no key upgrade in the recovery log.
  - `twrp` CLI commands queue behind the GUI: a `twrp mount` sent while the PIN page was open waited until the page closed.
  - Key check (owner's approval): rebooted to the system, which booted on `_a` with `/data` on `dm-48`; `cmd lock_settings
    verify` with the PIN unlocked user 0 (`sys.user.0.ce_available=true`, real names in `/data/media/0`). The recovery did
    not break or upgrade the keys.
  - Pending: fastbootd with the A/B slots (owner's request: it needs a boot control HAL in the recovery, HyOS990
    `scripts/bootctl_build.sh`, and ramdisk room).
- 22/12/2026 — **fastbootd with the A/B slots** (owner's request). Not built or tested yet.
  - The HyOS990 boot control HAL is AIDL (`android.hardware.boot-service.default`), while the fastbootd of this Android 12.1
    base only talks to the HIDL `IBootControl` 1.x (it reads the current slot from the HAL, and without one it saw metadata
    slot 0). `device.mk` now adds the AOSP default HIDL HAL for the recovery (`android.hardware.boot@1.2-impl.recovery`,
    libboot_control: the bootloader_control at offset 2048 of misc, the table of the HyOS990 kernel and `hyos_slot`),
    loaded passthrough inside fastbootd as AOSP recovery images do and declared passthrough in the recovery VINTF manifest;
    `fastbootd` and `android.hardware.fastboot@1.0-impl-mock` are listed again (the TWRP base built fastbootd anyway).
  - Read in the fox_12.1 sources first: every TWRP use of a boot HAL (`Set_Active_Slot`, which writes the active slot at
    start-up, and the slot UI) is under `#ifdef AB_OTA_UPDATER`, which this device does not set, so the recovery still
    never changes the slot by itself. In fastboot mode (`--fastboot` from the BCB) `startupArgs` sets
    `sys.usb.config=fastboot` early, init starts fastbootd, and `process_fastbootd_mode` shows the fastboot page; the OrangeFox
    startup script sets `orangefox.postinit.status`.
  - libboot_control takes the current slot from `ro.boot.slot_suffix`, which `hyos_slot_suffix.sh` sets on `fs` and deletes
    after start-up: the "clear" step now does nothing while `sys.usb.config=fastboot`, and a new rc action on that property
    runs the script again (sets the suffix when missing) and restarts fastbootd, so the HAL sees the slot whatever the order
    (also for fastboot entered from the running recovery). The current slot is the one the recovery uses (`hyos_slot
    recovery-slot`).
  - Run 51032400930 (commit `fecaef8`, image `7b00ed5f…`, ramdisk 16,400,400 bytes, boot HAL and fastboot mock in it) written
    from the system (read back equal; owner's approval). `adb reboot fastboot` started fastbootd (Windows sees "SAMSUNG
    Android Bootloader Interface"), but `slot-count 0`, empty `current-slot`, `has-slot:system no` (`is-logical:system_a
    yes`). Back in recovery (`fastboot reboot recovery`), fastbootd started by hand logged the cause: "VINTF parse error:
    Illformed file: /vendor/etc/vintf/manifest.xml: ... Passthrough HALs requires arch attribute". The whole recovery
    manifest was unreadable, so the boot HAL had no transport, and the keymaster, gatekeeper and health HALs could not
    register either (restart loop, `/data` closed in that recovery; the system is not affected). `ro.boot.slot_suffix`
    itself was set (`_a`). Fix: `<transport arch="64">passthrough</transport>`, and the workflow refuses a passthrough HAL
    without `arch` in the recovery manifests.

- 22/12/2026 — **fastbootd sees the HyOS990 slots** (run 51040321553, commit `2a258e0`, image `e097e97b…`, ramdisk 16,399,680
  bytes). Written from the previous recovery (read back equal; owner's approval). Recovery: keymaster, gatekeeper and health
  running, no VINTF error, metadata decrypted (`dm-8`), `twrp decrypt <PIN>` opened user 0. `adb reboot fastboot` then:
  `current-slot a`, `slot-count 2`, `has-slot:system yes`, `has-slot:boot no`, `slot-successful:a yes`/`b no`,
  `slot-unbootable:b yes` (the misc table as left on 22/12), `snapshot-update-status none`; `fastboot reboot` booted the
  system on `_a`. Nothing was written through fastboot. Next: the same in OrangeFox_y2s (owner's approval).
