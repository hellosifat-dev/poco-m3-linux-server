#!/bin/bash
# Makes ubuntu-root.tar.gz and rescue-root.tar. Runs as root on arm64 Ubuntu or Debian, for
# example on the phone once it runs, on an arm64 board or on a cloud machine.
#   sudo bash 00-make-inputs.sh OUTPUT_FOLDER
# Nothing personal goes into these archives.
set -euo pipefail
[ "$(id -u)" = 0 ] && [ "$(uname -m)" = aarch64 ] || { echo "Run as root on arm64." >&2; exit 1; }
OUT=$(realpath -m "${1:?output folder missing}"); mkdir -p "$OUT"
T=$(mktemp -d /var/tmp/citrus-inputs.XXXXXX)
R=$T/ubuntu; A=$T/rescue
cleanup() { for m in dev/pts dev proc; do mountpoint -q "$R/$m" && umount -l "$R/$m"; done
            if ! grep -q " $T" /proc/mounts; then rm -rf "$T"; fi; }
trap cleanup EXIT

echo "== Ubuntu"
U=https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release
curl -sfo "$T/sums" $U/SHA256SUMS
f=$(grep -o 'ubuntu-base-24.04.*-base-arm64.tar.gz' "$T/sums" | sort -V | tail -1)
curl -sfo "$T/$f" "$U/$f"; (cd "$T" && grep -F "*$f" sums | sha256sum -c)
mkdir -p "$R"; tar -xzpf "$T/$f" -C "$R"
mount -t proc proc "$R/proc"; mount --bind /dev "$R/dev"; mount --bind /dev/pts "$R/dev/pts"
rm -f "$R/etc/resolv.conf"; cp -L /etc/resolv.conf "$R/etc/resolv.conf"
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod 755 "$R/usr/sbin/policy-rc.d"  # start nothing
in_root() { chroot "$R" env DEBIAN_FRONTEND=noninteractive LC_ALL=C "$@"; }
sed -i 's/^Components: .*/Components: main restricted universe multiverse/' "$R/etc/apt/sources.list.d/ubuntu.sources"
in_root apt-get -q update | tail -1
in_root apt-get -q -y dist-upgrade > "$T/log" || { tail -20 "$T/log"; exit 1; }
PACKAGES="systemd systemd-sysv systemd-resolved systemd-timesyncd dbus udev kmod zstd
  openssh-server sudo wpasupplicant iw wireless-regdb hostapd dnsmasq-base qrencode iproute2 iputils-ping netbase nftables iptables
  ca-certificates curl wget nano less htop git tmux rsync bash-completion man-db
  unattended-upgrades fail2ban python3-systemd e2fsprogs dosfstools locales tzdata cron logrotate kbd python3 python3-pil fonts-ubuntu fonts-inter fonts-jetbrains-mono
  rmtfs tqftpserv qrtr-tools docker.io docker-compose-v2 docker-buildx"
in_root apt-get -q -y install --no-install-recommends $PACKAGES > "$T/log" || { tail -20 "$T/log"; exit 1; }
in_root dpkg --audit
in_root locale-gen en_US.UTF-8 > /dev/null; echo LANG=en_US.UTF-8 > "$R/etc/default/locale"
rm -f "$R/usr/sbin/policy-rc.d" "$R"/etc/ssh/ssh_host_* "$R/etc/resolv.conf"
rm -rf "$R"/var/cache/apt/archives/*.deb "$R"/var/lib/apt/lists/*; : > "$R/etc/machine-id"
umount -l "$R/dev/pts" "$R/dev" "$R/proc"
tar -C "$R" --numeric-owner --xattrs -cpf - . | gzip -1 > "$OUT/ubuntu-root.tar.gz"

echo "== Rescue system (Alpine)"
L=https://dl-cdn.alpinelinux.org/alpine/edge
curl -sfo "$T/releases" $L/releases/aarch64/latest-releases.yaml
f=$(grep -oE 'alpine-minirootfs-[0-9.]+-aarch64.tar.gz' "$T/releases" | head -1)
for x in "$f" "$f.sha256"; do curl -sfo "$T/$x" "$L/releases/aarch64/$x"; done; (cd "$T" && sha256sum -c "$f.sha256")
mkdir -p "$A"; tar -xzpf "$T/$f" -C "$A"; cp -L /etc/resolv.conf "$A/etc/resolv.conf"
chroot "$A" /sbin/apk add --no-cache -q dropbear wpa_supplicant iw kmod zstd e2fsprogs dosfstools \
    util-linux-misc busybox-extras rmtfs tqftpserv qrtr
rm -f "$A/etc/resolv.conf"
tar -C "$A" --numeric-owner -cpf "$OUT/rescue-root.tar" .
ls -l "$OUT"
