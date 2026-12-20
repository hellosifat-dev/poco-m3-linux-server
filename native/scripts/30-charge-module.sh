#!/bin/bash
# The kernel uses CFI and BTF: build with clang, and with pahole installed, or the module
# is refused at load time.
set -e; . "$(dirname "$0")/env.sh"; command -v pahole >/dev/null
cd $W/linux; export LLVM=-$CLANG; cp ../kpkg/boot/config .config
make -s olddefconfig; make -s -j$(nproc) modules_prepare 2>&1 | grep -v modpost || true
rm -rf $W/cl; cp -r $NATIVE/kernel/charge-limit $W/cl; make -s KBUILD_MODPOST_WARN=1 M=$W/cl modules >$W/cl.log 2>&1 || { tail $W/cl.log; exit 1; }
size() { llvm-readelf-$CLANG -S $1 | awk '/this_module/{print $7; exit}'; }
zstd -dqf ../kpkg/usr/lib/modules/$V/kernel/drivers/power/supply/qcom_smbx.ko.zst -o $W/ref.ko
[ "$(size $W/ref.ko)" = "$(size $W/cl/pmi632_charge_limit.ko)" ] || { echo "module layout differs from the kernel's"; exit 1; }
cp $W/cl/pmi632_charge_limit.ko $W/; ls -l $W/pmi632_charge_limit.ko
