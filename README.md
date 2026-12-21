# Poco M3 Linux server

Turns a spare Xiaomi Poco M3 (`citrus`) into a small Ubuntu server. Android is removed: Ubuntu
24.04 runs directly on a mainline kernel, with systemd, Docker and SSH over Wi-Fi or USB.

> **This erases the phone** and needs an unlocked bootloader. A wrong image can make a phone
> unusable. Only for codename `citrus`, not for `lime`, `pomelo` or other relatives. No warranty.

## What works

Tested on one phone on 2026-12-20, with a fresh installation made by these scripts.

| Item | State |
|---|---|
| Start without touching the phone, restart from Linux | Works; SSH answers after 40 to 50 s |
| Wi-Fi (WPA2) | Works, about 40 to 60 Mbit/s |
| Network over the USB cable | Works, about 240 Mbit/s |
| Docker, also with a database that survives restarts | Works |
| Fixed address, firewall, Wi-Fi that reconnects by itself | Works |
| Addresses that keep guessing SSH logins are blocked (fail2ban) | Works |
| Charging stops before the battery is full | Works |
| Rescue system in memory, SSH over USB | Works |
| Terminal and server state on the screen, Power and Volume buttons | Works |
| Menu on the buttons: Wi-Fi, screen light, restart, switch off | Works |
| New Wi-Fi away from home: own setup hotspot with a page and QR code | Works |
| `pocket-update`: Ubuntu, Docker apps and these programs at once | Works |
| Flashlight and vibration motor (`pocket-hw`, also in the menu) | Works; the driver answers, not yet seen and felt |
| microSD card, mounted at `/media/sdcard` | The card reader starts; not yet tried with a card |
| Touch, sound, camera, mobile network, Bluetooth | Not working or not tried |
| Running for weeks | Not tested |

The phone has 4 GB of memory (3.5 GB usable) and, in the 64 GB model, 44 GB of free space.

## Start

1. [docs/INSTALL.md](docs/INSTALL.md): build the images and install them
2. [docs/USE.md](docs/USE.md): daily use, battery, what to do when it does not answer
3. [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md): how it starts, and what was learned

বাংলা গাইড: [docs/USE_BN.md](docs/USE_BN.md)

There are no ready images to download: a finished image contains your Wi-Fi key and SSH key, so
everyone builds their own.

## Folders

| Folder | Content |
|---|---|
| `native/kernel` | Device tree, charging switch module, checksum of the kernel package |
| `native/boot` | First program after the kernel; also the rescue system |
| `native/rootfs` | Files added to Ubuntu |
| `native/scripts` | Build scripts, numbered in order |
| `docs/design` | Logo |
| `scripts` | Health check for the running server |

## Thanks

- [postmarketOS](https://postmarketos.org) for the kernel package
- [HJD-Dev365/lime-mainline](https://github.com/HJD-Dev365/lime-mainline), the port for the related
  Redmi 9T that our device tree is derived from
- [linux-msm](https://github.com/linux-msm) for `rmtfs`, `tqftpserv` and `qrtr`
- The screen uses the [JetBrains Mono](https://www.jetbrains.com/lp/mono/) and [Inter](https://rsms.me/inter/) fonts (SIL Open Font License), installed from Ubuntu's packages

## License

[GPL-2.0-only](LICENSE), like the Linux kernel. The device tree may also be used under BSD-3-Clause,
as its header says. Firmware is not part of this repository.

Not connected to Xiaomi, Poco, Canonical or postmarketOS.
