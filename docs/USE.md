# Use

Log in with your SSH key over Wi-Fi or over the USB cable (`172.16.42.1`). Passwords and root login
are off. Your user has `sudo` and Docker without a password, so whoever has the key controls the
server.

`ufw` is installed but off. Ports published by Docker are open to your network, and Docker opens
them even when `ufw` is on. Use `-p 127.0.0.1:8080:80` for something only the server should reach.
Do not expose the server to the internet without thinking about this.

Ubuntu installs security updates by itself. The kernel is not updated that way: build new images.

## Battery

`charge-limit.service` stops charging at 4.05 V and starts again at 3.88 V; the phone runs from USB in
between. A phone battery on a charger for months can still swell, which is a fire risk. Keep the phone
uncovered and cool, and look at it now and then.

## When it does not answer

1. Try the USB cable. If that works, the Wi-Fi address changed: see `ip addr`.
2. Hold Power for about 15 seconds. The phone restarts.
3. If Ubuntu cannot start, the rescue system starts in memory: `ssh root@172.16.42.1`. It goes to
   fastboot after 15 minutes unless the file `/run/stay` exists.
4. Power + Volume down starts fastboot.

**Do not use Power + Volume up.** It opens Xiaomi's recovery menu, and "Wipe data" there erases the
server.
