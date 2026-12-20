# How it works

1. The bootloader loads the `boot` partition: kernel, device tree and a small system in memory.
2. `native/boot/init` mounts `userdata` and starts Ubuntu. If that fails, or with `citrus.rescue` on the
   kernel command line, it stays in memory as the rescue system.
3. `citrus-rmtfs`, `citrus-tqftpserv` and `citrus-modem` start the modem processor, which the Wi-Fi chip
   (WCN3990) needs. Its firmware comes from the phone's own `modem` partition, mounted read-only.
   `rmtfs -r` keeps writes in memory, so the modem partitions stay unchanged.
4. `usb-gadget` makes the phone a USB network card. `grow-root` enlarges the file system once.

Kernel: postmarketOS package `linux-nura-qcom-sm61x5` 7.2.3. Our device tree leaves out
touch, sound and cameras.

5. `nftables` is the firewall, `zram-swap` adds compressed swap in memory, `wifi-watch.timer` checks every
   minute that the router answers.

6. The screen keeps the mode that the bootloader set. The device tree describes its picture memory as a
   `simple-framebuffer`, so the kernel draws its text console there. `init` switches the screen light
   on and shows `splash.gz`, the first frame of the start animation. `boot-splash.service` then plays
   the animation (`splash.py`: on a near-black ground the maker's mark, a cog with a star, turns,
   the name CogNova is typed out and a short headline comes in, set in Inter and JetBrains Mono) until
   `phone-screen.service` stops it and opens a tmux session on the screen. `screen-button.service`
   reads the buttons. `splash.py --first FILE` writes a new first frame after a change to the design.

## What was learned

- **The screen turns black unless its clocks are held.** The clock driver slows the display clock to
  19.2 MHz when it starts, and unused clocks are switched off later. The framebuffer node holds them.
- The POCO picture of the first seconds is inside `imagefv`, which is signed by Xiaomi and checked at
  start (secure boot); our own picture cannot go there. Its display driver (`DisplayDxe` in `xbl`)
  draws nothing and goes on when that partition does not hold an ELF file, so the picture can be
  removed. One phone was tested after zeroing the first 4 bytes, with three restarts. **This is a risk:**
  if a bootloader version does stop there, only Xiaomi's EDL service can repair the phone. First save
  the partition, then:

  ```sh
  sudo dd if=/dev/disk/by-partlabel/imagefv of=imagefv.img      # keep this file
  printf '\0\0\0\0' | sudo dd of=/dev/disk/by-partlabel/imagefv conv=notrunc,fsync
  # back: sudo dd if=imagefv.img of=/dev/disk/by-partlabel/imagefv conv=fsync
  ```

  The same partition holds the pictures of fastboot and of a low battery; they are gone as well.
- Ubuntu switches off at a short press of Power; `power-button.conf` changes that.
- **`recovery` must keep Xiaomi's image.** With another image in it, the bootloader refused to start
  Linux and stayed in fastboot. `super`, `cust` and `cache` can be empty.
- **`dtbo` must be erased,** or the bootloader changes our device tree.
- `fastboot boot` is not supported by this bootloader; images can only be tried by flashing.
- The kernel uses CFI and BTF. A module must be built with clang 20 or newer and with `pahole` (package
  `dwarves`) installed, or it is refused.
- Windows refuses the USB network if the gadget has no serial number.
- The Wi-Fi board data is `bdwlan.bin` from the `modem` partition, used as `board.bin`.
- The kernel lacks some modules that `ufw` needs, so the firewall is a plain `nftables` file.
- Ubuntu's `nftables.service` empties all rules on stop, also Docker's. `keep-docker.conf` changes that.
- Some routers do not answer ping; `wifi-watch` asks for the hardware address instead.
- The charging switch is bit 0 of register `0x1042` in the PMI632.
