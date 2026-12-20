#!/bin/bash
# citrus-boot.img starts Ubuntu. citrus-rescue.img stays in memory and touches nothing.
set -eo pipefail; . "$(dirname "$0")/env.sh"; umask 022
R=$W/root; rm -rf "$R"; mkdir -p "$R"; tar -xpf "$DATA/inputs/rescue-root.tar" -C "$R" --numeric-owner
aarch64-linux-gnu-gcc -static -Os -o "$R/sbin/reboot-mode" "$NATIVE/boot/reboot-mode.c"
install -m755 "$NATIVE/boot/init" "$R/init"; install -m644 "$NATIVE/boot/splash.gz" "$R/splash.gz"
install -d -m700 "$R/root" "$R/root/.ssh"; install -m600 "$SSH_PUBLIC_KEY" "$R/root/.ssh/authorized_keys"

# the kernel modules the rescue system needs
S=$W/kpkg/usr/lib/modules/$V; D=$R/usr/lib/modules/$V; mkdir -p "$D/extra"
if [ ! "$R/lib" -ef "$R/usr/lib" ]; then rm -rf "$R/lib/modules"; ln -s ../usr/lib/modules "$R/lib/modules"; fi
cp "$S"/modules.* "$D/"; cp "$W/pmi632_charge_limit.ko" "$D/extra/"
for d in arch crypto fs lib net drivers/{firmware,iio,leds,power,remoteproc,rpmsg,soc,usb,watchdog} drivers/net/wireless/ath; do
    [ -d "$S/kernel/$d" ] || continue
    mkdir -p "$D/kernel/$(dirname $d)"; cp -r "$S/kernel/$d" "$D/kernel/$(dirname $d)/"
done
depmod -b "$R/usr" "$V" 2>/dev/null || depmod -b "$R" "$V"

F=$R/lib/firmware/ath10k/WCN3990/hw1.0; mkdir -p "$F"
for f in firmware-5.bin board-2.bin; do
    [ -s "$DATA/inputs/$f" ] || curl -sfL -o "$DATA/inputs/$f" "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/main/ath10k/WCN3990/hw1.0/$f"
    cp "$DATA/inputs/$f" "$F/"
done
(cd "$R" && find . | cpio -o -H newc --quiet | gzip -9) > "$W/initramfs.gz"
gunzip -c "$W/kpkg/boot/vmlinuz" > "$W/Image" 2>/dev/null || cp "$W/kpkg/boot/vmlinuz" "$W/Image"

# mkbootimg of Ubuntu 24.04 imports a module it does not ship; it is not needed here
mkdir -p "$W/stub/gki"; touch "$W/stub/gki/__init__.py"
echo 'def generate_gki_certificate(*a, **k): raise SystemExit(1)' > "$W/stub/gki/generate_gki_certificate.py"
make_image() { # file, extra kernel options
    PYTHONPATH=$W/stub mkbootimg --header_version 2 --pagesize 4096 --base 0 \
        --kernel_offset 0x8000 --ramdisk_offset 0x1000000 --second_offset 0xf00000 --tags_offset 0x100 --dtb_offset 0x1f00000 \
        --os_version 13.0.0 --os_patch_level 2023-07 \
        --cmdline "console=tty0 loglevel=3 systemd.show_status=auto vt.global_cursor_default=0 log_buf_len=2M panic=15 rdinit=/init$2" \
        --kernel "$W/Image" --ramdisk "$W/initramfs.gz" --dtb "$W/citrus.dtb" -o "$1"; }
make_image "$DATA/images/citrus-boot.img" ""
make_image "$DATA/images/citrus-rescue.img" " citrus.rescue"
ls -l "$DATA"/images/citrus-{boot,rescue}.img
