#!/bin/bash
set -e; . "$(dirname "$0")/env.sh"; cd $W/linux/arch/arm64/boot/dts/qcom
cp $NATIVE/kernel/sm6115-xiaomi-citrus.dts .
aarch64-linux-gnu-gcc -E -nostdinc -I . -I ../../../../../include -undef -D__DTS__ -x assembler-with-cpp sm6115-xiaomi-citrus.dts -o $W/citrus.pre.dts
dtc -q -I dts -O dtb -o $W/citrus.dtb $W/citrus.pre.dts
[ "$(fdtget $W/citrus.dtb / model)" = "Xiaomi Poco M3" ]; ls -l $W/citrus.dtb
