#!/bin/bash
# Kernel package of postmarketOS and the matching kernel source.
set -e; . "$(dirname "$0")/env.sh"; cd $W
# The mirror drops old versions, so a copy is kept in inputs.
A=linux-nura-qcom-sm61x5-$KVER-r1.apk
[ -f $DATA/inputs/$A ] || curl -sfL -o $DATA/inputs/$A https://mirror.postmarketos.org/postmarketos/main/aarch64/$A
cp $DATA/inputs/$A k.apk
echo "$(cat $NATIVE/kernel/package.sha256)  k.apk" | sha256sum -c
[ -d kpkg/usr ] || { mkdir -p kpkg; tar -xzf k.apk -C kpkg 2>/dev/null || true; }
[ -d kpkg/usr/lib/modules/$V ]
[ -d linux ] || git clone -q --depth 1 --branch v$KVER https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git linux
