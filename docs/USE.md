# Use

Log in with your SSH key over Wi-Fi or over the USB cable (`172.16.42.1`). Passwords and root login
are off. Your user has `sudo` and Docker without a password, so whoever has the key controls the
server.

The firewall in `/etc/nftables.conf` lets in SSH (22) and web (80, 443) and closes other ports on Wi-Fi.
The USB cable is not restricted. After a change: `sudo systemctl restart nftables`.

**Ports published by Docker do not pass this firewall** and are open to your network. Use `-p 127.0.0.1:8080:80` for something only the server should reach.

## From outside the home

This needs a public address: the one shown by the router must equal the one a "what is my IP" page shows.
Forward ports in the router to the fixed address of the server, for example:

| Outside | Server | For |
|---|---|---|
| 2222 | 22 | SSH: `ssh -p 2222 USER@PUBLIC_ADDRESS` |
| 80, 443 | 80, 443 | Websites |

Forward single ports; do not put the server in the router's DMZ. Passwords are off, SSH accepts at most
20 new connections a minute from one address, and bots will try anyway. Protect the key with a
passphrase (`ssh-keygen -p`). Serve websites over HTTPS.


Ubuntu installs security updates by itself. The kernel is not updated that way: build new images.

`/srv/apps` belongs to your user: a good place for one folder per app, each with its `compose.yaml`.

On the same network the server also answers to its name, for example `pocom3.local`.

## Battery

`charge-limit.service` stops charging at 4.05 V and starts again at 3.88 V; the phone runs from USB in
between. A phone battery on a charger for months can still swell, which is a fire risk. Keep the phone
uncovered and cool, and look at it now and then.

## When it does not answer

1. Try the USB cable. If that works, look at the Wi-Fi: `ip addr`,
   `journalctl -u wpa_supplicant@wlan0`. The server restarts its Wi-Fi by itself when the router does not
   answer for three minutes.
2. Hold Power for about 15 seconds. The phone restarts.
3. If Ubuntu cannot start, the rescue system starts in memory: `ssh root@172.16.42.1`. It goes to
   fastboot after 15 minutes unless the file `/run/stay` exists.
4. Power + Volume down starts fastboot.

**Do not use Power + Volume up.** It opens Xiaomi's recovery menu, and "Wipe data" there erases the
server.
