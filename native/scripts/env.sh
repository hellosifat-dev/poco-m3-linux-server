# Shared settings of the build scripts. They run on Ubuntu 24.04 (also WSL) as root.
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
NATIVE=$REPO/native
CONFIG=${CONFIG:-$REPO/config.sh}
[ -f "$CONFIG" ] || { echo "No $CONFIG. Copy config.example.sh to config.sh first." >&2; exit 1; }
. "$CONFIG"
DATA=${DATA:-$REPO/build}      # inputs and finished images
W=${W:-/var/tmp/citrus}        # work folder, can be deleted
KVER=7.2.3                     # kernel version
V=$KVER-sm61x5                 # name of its modules folder
CLANG=20
export ARCH=arm64
mkdir -p "$W" "$DATA/inputs" "$DATA/images"
