#!/bin/sh
# Health check of the server. Changes nothing.  sh scripts/check-server.sh [SSH host, default poco]
ssh -o ConnectTimeout=10 "${1:-poco}" sh -s <<'REMOTE'
bad=0; check() { if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: $2"; bad=1; fi; }
check "system" "$(systemctl is-system-running)" running
for s in ssh docker nftables zram-swap wifi-watch.timer charge-limit phone-screen screen-button citrus-rmtfs citrus-tqftpserv wpa_supplicant@wlan0 systemd-networkd; do
    check "$s" "$(systemctl is-active $s)" active
done
check "web access" "$(curl -s -m 15 -o /dev/null -w '%{http_code}' https://ports.ubuntu.com/)" 200
echo "      $(uptime -p), disk $(df -h / | awk 'NR==2{print $4}') free, memory $(free -h | awk 'NR==2{print $7}') available"
echo "      charging switch: $(cat /sys/bus/platform/drivers/pmi632-charge-limit/*/charging_enabled) (1 = on), CPU $(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) C"
exit $bad
REMOTE
