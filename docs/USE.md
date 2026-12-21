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
20 new connections a minute from one address, and an address with 5 failed logins in 10 minutes is blocked
for an hour, longer when it returns (fail2ban; `sudo fail2ban-client status sshd` lists them). Addresses
of your own network are never blocked. Bots will try anyway. Protect the key with a
passphrase (`ssh-keygen -p`). Serve websites over HTTPS.


Ubuntu installs security updates by itself. `pocket-update` updates everything at once: Ubuntu packages,
then the Docker apps in `/srv/apps`; `pocket-update --self` also brings the Pocket Linux programs (screen,
buttons, Wi-Fi helpers) up to date from this repository. The kernel is not updated that way: build new images.

## Wi-Fi away from home

The server keeps the networks from `config.sh` and any you add. On the home networks it takes its fixed
address; on any other network it asks that network for one.

```sh
pocket-wifi                      # saved networks and the connection now
pocket-wifi scan                 # networks in reach
pocket-wifi add NAME PASSWORD    # save a network; the newest is preferred
pocket-wifi remove NAME
pocket-wifi setup on|off         # the setup hotspot, see below
```

Without a computer: when no saved network has been in reach for about two minutes, the phone opens its own
Wi-Fi, `PocketLinux-XXXX`. Its name, password and a QR code show in the tab Network. Join it with a phone,
and a page opens (or go to `http://10.42.0.1`) to choose a network and type its password. Once the server
is connected, the hotspot turns off by itself. The buttons can do the same (menu, below).

`/srv/apps` belongs to your user: a good place for one folder per app, each with its `compose.yaml`.

On the same network the server also answers to its name, for example `server-m3.local`.

So that `ssh USER@server-m3` (or the fixed address) uses the right key without options, add to
`~/.ssh/config` on your computer:

```
Host server-m3 server-m3.local FIXED_ADDRESS
    HostName FIXED_ADDRESS
    IdentityFile ~/.ssh/YOUR_KEY
    IdentitiesOnly yes
```

## Screen

The screen shows the state of the server and a terminal. It has no touch; use the buttons:

| Button | Does |
|---|---|
| Volume | Next or previous tab: Home, Apps, Monitor, Network, Logs, Help |
| Power, short | Light on or off |
| Power, held for a second | Opens the menu |
| Power, held for about 15 seconds | The phone restarts by itself (when nothing else answers) |

The menu: Volume moves, Power chooses, Power held closes it. It shows the Wi-Fi connection, joins a network
in reach (a password is typed letter by letter: Volume picks a key, Power types it, Power held jumps to
the next group a, 0, A, symbols, Delete/Join), turns the setup hotspot on or off, forgets a network, sets
the screen light and how soon the screen turns off, and restarts or switches off the phone (each after a
question, so a long press cannot switch the server off by mistake).

The light goes off after 10 minutes without a button, which saves power and keeps the screen from wearing.
Any button brings it back; the setup hotspot switches it on by itself so its name and password can be read.

Over SSH, `phone-screen` opens the same terminal: what you type appears on the phone. Leave with Ctrl-b, then d.

```sh
phone-screen run "docker ps"   # run a command on the screen
phone-screen tab Logs          # show a tab
phone-screen light 40          # brightness in percent
phone-screen theme sampan      # light; the default is cognova (dark), the Ubuntu look is ubuntu
```

`pocket` shows the logo and the state of the server in any terminal, also at every login. The system calls
itself Pocket Linux; its packages and updates are those of Ubuntu 24.04, and programs still see `ID=ubuntu`.

Anyone near the phone can read the screen. Switch the light off if that matters. The name, the logo and
the colours are in `/usr/local/lib/phone-screen`.

## Parts of the phone

```sh
pocket-hw                 # flashlight, vibration motor and memory card
pocket-hw torch on|off    # the flashlight on the back, as a torch
pocket-hw vibrate 500     # the motor, in milliseconds
```

A microSD card is mounted at `/media/sdcard` when it is put in (exFAT, FAT, ext4; NTFS read only); the
tabs Home and Monitor then show its space. The menu of the buttons switches the flashlight and tries the
motor too.

## Battery

`charge-limit.service` stops charging at 4.05 V and starts again at 3.88 V; the phone runs from USB in
between. While charging, the battery reads up to 0.4 V higher than it is, so charging pauses for 15 seconds
every 5 minutes for a reading at rest. The screen shows the charge guessed from that reading.

Use a wall charger. A computer's USB port gives the phone about as much as it uses, so the battery hardly
fills there, and with the light on it can even run down. A phone battery on a charger for months can still swell, which is a fire risk. Keep the phone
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
