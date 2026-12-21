# সার্ভার কীভাবে ব্যবহার করবেন

ফোনে Android নেই, সরাসরি Ubuntu 24.04 চলে। ফোন চালু হলে server নিজেই ওঠে। Screen-এ server-এর অবস্থা আর terminal দেখা যায়।

```sh
ssh USER@ADDRESS        # Wi-Fi দিয়ে, address router-এ দেখা যায়
ssh USER@172.16.42.1    # USB cable দিয়ে
```

- Volume button দিয়ে ট্যাব বদলায়, Power একবার চাপলে screen-এর আলো on/off হয়। Touch কাজ করে না।
- Power ১ সেকেন্ড চেপে ধরলে menu খোলে: Wi-Fi বদলানো (password-ও button দিয়ে লেখা যায়), setup hotspot, screen-এর আলো, কতক্ষণ পরে screen নিভবে, restart, বন্ধ। Restart আর বন্ধ করার আগে প্রশ্ন করে, তাই ভুল করে বন্ধ হয় না।
- কোনো button না চাপলে ১০ মিনিট পরে screen নিজে নিভে যায়; যেকোনো button চাপলে জ্বলে।
- Wall charger ব্যবহার করুন। Computer-এর USB থেকে ফোন প্রায় যতটা খরচ করে ততটুকুই পায়, ব্যাটারি ভরে না। Volume দিয়ে নড়ে, Power দিয়ে বাছাই, Power চেপে ধরলে বন্ধ।
- বাইরে নিয়ে গেলে: চেনা Wi-Fi না পেলে ২ মিনিট পরে ফোন নিজের Wi-Fi খোলে (`PocketLinux-XXXX`)। নাম, password আর QR code Network ট্যাবে দেখা যায়। অন্য ফোন দিয়ে ওটায় ঢুকলে একটা page খোলে, সেখান থেকে নতুন Wi-Fi বেছে password দিন। Computer থেকে: `pocket-wifi add NAME PASSWORD`।
- Flashlight: `pocket-hw torch on` / `off`, vibration: `pocket-hw vibrate 500`; menu থেকেও করা যায়। microSD card দিলে `/media/sdcard`-এ পাওয়া যায়।
- `pocket-update` দিলে সব update হয়; `pocket-update --self` দিলে এই project-এর programs-ও।
- `phone-screen` command দিলে computer থেকে যা লিখবেন, ফোনের screen-এও তা দেখা যাবে।
- ফোন USB বা চার্জারে লাগানো রাখুন। ব্যাটারি বেশি ভরলে charging নিজে থামে।
- মাঝে মাঝে দেখুন ব্যাটারি ফুলছে কিনা। ফোন ঢেকে রাখবেন না।
- SSH private key কাউকে দেবেন না। ওটাই server-এ ঢোকার একমাত্র চাবি।
- Wi-Fi দিয়ে না ঢুকলে USB দিয়ে ঢুকুন, `ip addr` দিয়ে নতুন address দেখুন।
- একদম সাড়া না দিলে Power button ১৫ সেকেন্ড চেপে রাখুন।
- Power + Volume up একসাথে চাপবেন না। Xiaomi recovery খোলে, সেখানে "Wipe data" দিলে server মুছে যাবে।

Install করার নিয়ম: [INSTALL.md](INSTALL.md)
