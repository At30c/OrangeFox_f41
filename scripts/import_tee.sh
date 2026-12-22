#!/usr/bin/env bash
# Copies what the recovery needs for metadata/FBE decryption into
# device/samsung/f41/recovery/root/vendor/, with TEE-SHA256SUMS and TEE-ORIGIN:
# - from the LineageOS 24.0 f41 vendor extracted by HyOS990 (scripts/lineage_vendor.sh): tzdaemon,
#   tzts_daemon, the Samsung keymaster 4.0 service, every vendor library they and the gatekeeper
#   need (followed through DT_NEEDED), the trusted applications below and etc/ueventd.rc (the
#   recovery ueventd reads it: /dev/tzdev 0666 for tzdaemon, which runs as system);
# - from HyOS990 `bash scripts/gatekeeper_build.sh f41 --output out/gatekeeper/f41`: a HIDL 1.0
#   gatekeeper over the LineageOS TEEGRIS backend. TWRP 12.1 only speaks the HIDL gatekeeper and
#   the vendor one is AIDL (built against a newer libbinder_ndk), as on the S20+.
# Adapted from OrangeFox_y2s scripts/import_tee.sh (At30c). By At30c, Apache-2.0. The blobs are
# Samsung proprietary files shipped in the LineageOS f41 build (Parbindar7); copied unchanged.
#
# Usage: scripts/import_tee.sh [HYOS990_DIR]
set -Eeuo pipefail
root=$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd)
hyos=${1:-$root/../HyOS990}
dst="$root/device/samsung/f41/recovery/root/vendor"
shopt -s nullglob
vendors=("$hyos"/out/extract/lineage/f41/*/fs/vendor)
(( ${#vendors[@]} == 1 )) || {
    echo "Error: expected one LineageOS f41 vendor under $hyos/out/extract/lineage/f41 (found ${#vendors[@]})" >&2
    exit 1
}
src=${vendors[0]}
build=${src%/fs/vendor}; build=${build##*/}
gk="$hyos/out/gatekeeper/f41"
readelf=$(command -v llvm-readelf || command -v readelf) || { echo "Error: readelf missing" >&2; exit 1; }

bins=(bin/tzdaemon bin/tzts_daemon bin/hw/android.hardware.keymaster@4.0-service.samsung)
gk_file=bin/hw/android.hardware.gatekeeper@1.0-service.teegris
# TEEGRIS authenticates the client by its executable path: the gatekeeper TA opened a session only
# for the LineageOS path (OrangeFox_y2s, 29/11/2026), so our HIDL service is installed under it.
gk_installed=bin/hw/android.hardware.gatekeeper-service.teegris
# Provided by the recovery itself (TWRP 12.1 system).
system_libs=" libc.so libdl.so libm.so liblog.so libvndksupport.so android.hardware.gatekeeper@1.0.so "
# Trusted applications (names are ASCII in hex): the two root tasks, "SKM", "SKPM", "KEYMST"
# (libkeymaster_helper.so), "GATEKE" (the gatekeeper), and every TA driver, among them "\0STST\x0b",
# the ICCC driver: on the S20+ the keymaster took its root of trust (OS patch level of the keys)
# from ICCC, and without it the recovery could not open keys made by the system.
tas=(tee/00000000-0000-0000-0000-000000010081 tee/00000000-0000-0000-0000-000000020081
     tee/00000000-0000-0000-0000-000000534b4d tee/00000000-0000-0000-0000-0000534b504d
     tee/00000000-0000-0000-0000-4b45594d5354 tee/00000000-0000-0000-0000-474154454b45)
for f in "$src"/tee/driver/*; do tas+=("tee/driver/${f##*/}"); done
config=(etc/ueventd.rc)

[[ -f $gk/$gk_file ]] || { echo "Error: missing $gk/$gk_file (bash scripts/gatekeeper_build.sh f41 --output out/gatekeeper/f41 in HyOS990)" >&2; exit 1; }
for f in "${bins[@]}" "${tas[@]}" "${config[@]}"; do
    [[ -f $src/$f ]] || { echo "Error: missing $src/$f" >&2; exit 1; }
done

# Vendor libraries: the DT_NEEDED closure of the binaries inside the vendor.
libs=() seen=" " queue=("${bins[@]/#/$src/}" "$gk/$gk_file")
while (( ${#queue[@]} )); do
    f=${queue[0]}; queue=("${queue[@]:1}")
    while read -r n; do
        [[ -z $n || $seen == *" $n "* ]] && continue
        seen+="$n "
        if [[ -f $src/lib64/$n ]]; then
            libs+=("lib64/$n"); queue+=("$src/lib64/$n")
        elif [[ $system_libs != *" $n "* ]]; then
            echo "Error: $n (needed by ${f##*/}) is neither in the vendor nor in the recovery" >&2
            exit 1
        fi
    done < <("$readelf" -d "$f" | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p')
done

files=("${bins[@]}" "${libs[@]}" "${tas[@]}" "${config[@]}")
rm -rf -- "$dst/bin" "$dst/lib64" "$dst/tee" "$dst/etc/ueventd.rc"
for f in "${files[@]}"; do
    install -D -m "$([[ $f == bin/* ]] && echo 0755 || echo 0644)" -- "$src/$f" "$dst/$f"
done
install -D -m 0755 -- "$gk/$gk_file" "$dst/$gk_installed"
all=("${files[@]}" "$gk_installed")
mapfile -t sorted < <(printf '%s\n' "${all[@]}" | LC_ALL=C sort)
(cd "$dst" && sha256sum -- "${sorted[@]}") > "$dst/TEE-SHA256SUMS"
{ printf 'origin=HyOS990 out/extract/lineage/f41/%s/fs/vendor (%s files)\n' "$build" "${#files[@]}"
  sed 's/^/gatekeeper: /' "$gk/origin.txt"; } > "$dst/TEE-ORIGIN"
printf 'Imported %s files from %s and the HIDL gatekeeper (%s bytes).\n' "${#files[@]}" "$build" \
    "$(cd "$dst" && du -cb -- "${all[@]}" | tail -1 | cut -f1)"
