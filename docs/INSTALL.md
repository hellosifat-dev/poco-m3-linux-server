# Install

## You need

- A Poco M3, codename `citrus`, with an **unlocked bootloader**. Xiaomi's Mi Unlock tool does that;
  it erases the phone and can ask you to wait for days.
- The official fastboot ROM for `citrus`, to be able to go back. Not older than the installed one:
  Xiaomi's anti-rollback can brick the phone.
- A computer with `fastboot`, and Ubuntu 24.04 (WSL on Windows works).
- Once, an arm64 Ubuntu or Debian: a Raspberry Pi, a cloud machine, or a phone that already runs this.

Tested with the firmware of MIUI V14.0.2.0.SJFMIXM on the phone. The Wi-Fi firmware is read from the
phone's own `modem` partition.

## 1. Back up

Copy your photos and files. With root or a custom recovery, also copy `persist`, `modemst1`,
`modemst2`, `fsg` and `recovery`. They hold the IMEI and calibration of this one phone: keep the
copies private. This project does not write to them.

## 2. Settings

    cp config.example.sh config.sh

Fill in `config.sh`. It is ignored by git.

## 3. Base archives, on arm64

    sudo bash native/scripts/00-make-inputs.sh out

Copy `out/ubuntu-root.tar.gz` and `out/rescue-root.tar` to `build/inputs/` on the computer.

## 4. Images, on Ubuntu 24.04 as root

    apt install clang-20 lld-20 llvm-20 dwarves gcc-aarch64-linux-gnu device-tree-compiler \
        mkbootimg android-sdk-libsparse-utils flex bison bc cpio zstd kmod libssl-dev libelf-dev \
        libcap2-bin python3 git curl make file
    bash native/scripts/build-all.sh

If Ubuntu has no `clang-20`, take it from [apt.llvm.org](https://apt.llvm.org). On Windows keep the
work folder inside WSL; that is the default (`/var/tmp/citrus`, about 4 GB).

The postmarketOS mirror removes old kernel packages. If the download fails, the version has moved
on: change `KVER` and `native/kernel/package.sha256`, and test with the rescue image first.

## 5. Flash

Volume down + Power starts fastboot. If several phones are connected, find the right one; the answer
must be `citrus`:

    fastboot devices
    fastboot -s SERIAL getvar product

Try the rescue image first. It changes nothing on `userdata`:

    cd build/images
    fastboot -s SERIAL flash boot citrus-rescue.img
    fastboot -s SERIAL erase dtbo
    fastboot -s SERIAL reboot
    ssh root@172.16.42.1          # over the USB cable
    reboot-mode bootloader        # on the phone: back to fastboot

Then the server. **This erases everything on the phone:**

    fastboot -s SERIAL flash boot citrus-boot.img
    fastboot -s SERIAL flash userdata citrus-rootfs.simg
    fastboot -s SERIAL reboot

Writing `userdata` can take five minutes after fastboot seems finished. Do not unplug the cable.

Leave the `recovery` partition as it is, see [HOW_IT_WORKS.md](HOW_IT_WORKS.md).

## 6. Connect

    ssh USER@172.16.42.1          # USB cable
    ssh USER@ADDRESS              # Wi-Fi; the router shows the address

For a fixed address set `WIFI_ADDRESS` in `config.sh`, outside the range the router hands out, or make a
reservation in the router. Both together are fine. With a `poco` entry in `~/.ssh/config`:

    sh scripts/check-server.sh poco

## Back to Android

Flash the official ROM for `citrus`. Do not lock the bootloader while doing that. The server is
erased.
