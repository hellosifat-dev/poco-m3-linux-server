#!/bin/bash
# citrus-rootfs.simg: Ubuntu with our files, the kernel modules and the values from config.sh.
set -eo pipefail; . "$(dirname "$0")/env.sh"; umask 022
R=$W/ubuntu; U=$R/etc/systemd/system
rm -rf "$R"; mkdir -p "$R"; tar -xzpf "$DATA/inputs/ubuntu-root.tar.gz" -C "$R" --numeric-owner --xattrs

# files of this repository
(cd "$NATIVE/rootfs"; find . -type f) | while read -r f; do install -D -o root -g root -m 644 "$NATIVE/rootfs/$f" "$R/$f"; done
chmod 755 "$R"/usr/local/bin/* "$R"/usr/local/sbin/* "$R"/usr/local/lib/phone-screen/{font,pages,splash,menu}.py "$R/etc/update-motd.d/00-pocket"
chmod -x "$R"/etc/update-motd.d/{00-header,10-help-text,50-motd-news,60-unminimize}   # the greeting of Ubuntu
setcap cap_net_raw+ep "$R/usr/bin/ping"

# kernel modules and Wi-Fi firmware
rm -rf "$R/usr/lib/modules/$V"; mkdir -p "$R/usr/lib/modules"; cp -r "$W/kpkg/usr/lib/modules/$V" "$R/usr/lib/modules/"
install -D -m644 "$W/pmi632_charge_limit.ko" "$R/usr/lib/modules/$V/extra/pmi632_charge_limit.ko"
install -D -m644 "$W/leds-qcom-flash.ko" "$R/usr/lib/modules/$V/extra/leds-qcom-flash.ko"
depmod -b "$R" "$V"; chown -R root:root "$R/usr/lib/modules"
install -D -m644 "$W/kpkg/boot/config" "$R/boot/config-$V"
install -D -m644 "$DATA/inputs/firmware-5.bin" "$R/usr/lib/firmware/ath10k/WCN3990/hw1.0/firmware-5.bin"; mkdir -p "$R/mnt/modem"

# name, time zone, user
echo "$SERVER_HOSTNAME" > "$R/etc/hostname"
printf '127.0.0.1 localhost\n127.0.1.1 %s\n::1 localhost ip6-localhost\n' "$SERVER_HOSTNAME" > "$R/etc/hosts"
[ -f "$R/usr/share/zoneinfo/$SERVER_TIMEZONE" ]; ln -sf "/usr/share/zoneinfo/$SERVER_TIMEZONE" "$R/etc/localtime"; echo "$SERVER_TIMEZONE" > "$R/etc/timezone"
useradd --prefix "$R" -m -s /bin/bash "$SERVER_USER"
for g in sudo adm systemd-journal docker; do usermod --prefix "$R" -aG $g "$SERVER_USER"; done
ids=$(awk -F: -v u="$SERVER_USER" '$1==u{print $3":"$4}' "$R/etc/passwd"); H=$R/home/$SERVER_USER
[ -f "$H/.bashrc" ] || cp -r "$R/etc/skel/." "$H/"
install -d -m700 "$H/.ssh"; install -m600 "$SSH_PUBLIC_KEY" "$H/.ssh/authorized_keys"; chown -R "$ids" "$H"; chmod 750 "$H"
echo "$SERVER_USER ALL=(ALL) NOPASSWD: ALL" > "$R/etc/sudoers.d/$SERVER_USER"; chmod 440 "$R/etc/sudoers.d/$SERVER_USER"
echo "AllowUsers $SERVER_USER" >> "$R/etc/ssh/sshd_config.d/10-pocketlinux.conf"

# Wi-Fi: only the derived key is stored, not the password
wifi_network() {  # name, password, priority
	local key ssid
	key=$(WIFI_SSID=$1 WIFI_PASSWORD=$2 python3 -c 'import hashlib,os;e=os.environb;print(hashlib.pbkdf2_hmac("sha1",e[b"WIFI_PASSWORD"],e[b"WIFI_SSID"],4096,32).hex())')
	ssid=$(printf %s "$1" | od -An -v -tx1 | tr -d ' \n')
	# id_str=home: here the server takes its fixed address (wifi-address); pocket-wifi adds others
	printf 'network={\n\tssid=%s\n\tpsk=%s\n\tpriority=%s\n\tid_str="home"\n}\n' "$ssid" "$key" "$3"
}
mkdir -p "$R/etc/wpa_supplicant"
(umask 077
 printf 'ctrl_interface=/run/wpa_supplicant\nupdate_config=0\ncountry=%s\n' "$WIFI_COUNTRY"
 wifi_network "$WIFI_SSID" "$WIFI_PASSWORD" 2
 # a second network on the same router (for example its other band) is used when the first is out of reach
 [ -z "${WIFI_SSID2:-}" ] || wifi_network "$WIFI_SSID2" "$WIFI_PASSWORD2" 1
) > "$R/etc/wpa_supplicant/wpa_supplicant-wlan0.conf"
# the chip has no address of its own; a fixed one lets the router recognise the phone (only wlan0,
# not the setup hotspot that pocket-wifi adds)
mac=${WIFI_MAC:-02:$(od -An -N5 -tx1 /dev/urandom | sed 's/^ //;s/ /:/g')}
printf '[Match]\nDriver=ath10k_snoc\nOriginalName=wlan0\n[Link]\nName=wlan0\nMACAddressPolicy=none\nMACAddress=%s\n' "$mac" > "$R/etc/systemd/network/10-wlan.link"
if [ -n "$WIFI_ADDRESS" ]; then
    case $WIFI_ADDRESS in */*) ;; *) echo "WIFI_ADDRESS needs a prefix, such as /24" >&2; exit 1;; esac
    [ -n "$WIFI_GATEWAY" ] || { echo "WIFI_ADDRESS needs WIFI_GATEWAY" >&2; exit 1; }
    # only on the home networks; elsewhere 30-wifi.network asks the network for an address
    install -d "$R/etc/pocket"
    printf '[Match]\nName=wlan0\n[Network]\nAddress=%s\nGateway=%s\nDNS=%s\nMulticastDNS=yes\n' \
        "$WIFI_ADDRESS" "$WIFI_GATEWAY" "$WIFI_DNS" > "$R/etc/pocket/wifi-home.network"
fi
install -d -o "${ids%:*}" -g "${ids#*:}" "$R/srv/apps"
rm -f "$R/etc/resolv.conf"; ln -s ../run/systemd/resolve/stub-resolv.conf "$R/etc/resolv.conf"

# services
sc() { systemctl --root="$R" "$@" 2>/dev/null; }
for u in systemd-networkd systemd-resolved systemd-timesyncd wpa_supplicant@wlan0 docker usb-gadget grow-root \
         nftables fail2ban zram-swap wifi-watch.timer wifi-address \
         citrus-rmtfs citrus-tqftpserv citrus-modem charge-limit phone-screen screen-button boot-splash; do
    sc enable $u || true; [ "$(sc is-enabled $u)" = enabled ] || { echo "not enabled: $u" >&2; exit 1; }
done
# ssh.service instead of the socket
mkdir -p "$U/multi-user.target.wants"; rm -f "$U/sockets.target.wants/ssh.socket" "$U/ssh.service.requires/ssh.socket"
ln -sf /usr/lib/systemd/system/ssh.service "$U/multi-user.target.wants/ssh.service"; ln -sf /usr/lib/systemd/system/ssh.service "$U/sshd.service"
for u in wpa_supplicant rmtfs tqftpserv getty@tty1; do sc disable $u || true; done
rm -f "$U/multi-user.target.wants/ufw.service"   # older base archives contain it; nftables is used
sc mask rmtfs.service tqftpserv.service hostapd.service motd-news.service motd-news.timer sleep.target suspend.target hibernate.target systemd-networkd-wait-online.service
sc set-default multi-user.target

# image; grow-root.service enlarges it on the first start
I=$W/rootfs.img; rm -f "$I"; truncate -s 4G "$I"
mkfs.ext4 -q -L pocketlinux -E lazy_itable_init=0,lazy_journal_init=0 -O ^metadata_csum_seed,^orphan_file -d "$R" "$I"
e2fsck -fn "$I" 2>&1 | tail -1
img2simg "$I" "$DATA/images/citrus-rootfs.simg"; ls -l "$DATA/images/citrus-rootfs.simg"
