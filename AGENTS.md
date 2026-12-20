# Notes for AI agents

1. Never unlock, flash, erase or restart a phone without the owner's approval. Flashing `userdata`
   erases the whole server.
2. Check `fastboot -s SERIAL getvar product` before flashing; it must say `citrus`.
3. Never commit serial numbers, IMEI, partition backups, Wi-Fi data, keys, `config.sh` or images.
4. Never flash firmware older than the installed one, and leave `recovery` alone.
5. If Wi-Fi does not answer, try the USB cable before assuming a hang.
