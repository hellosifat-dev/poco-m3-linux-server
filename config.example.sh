# Copy to config.sh (ignored by git) and fill in. The finished images contain these values:
# do not share them.

SERVER_HOSTNAME=server-m3
SERVER_USER=admin1                          # gets sudo and docker without a password
SERVER_TIMEZONE=Etc/UTC
SSH_PUBLIC_KEY=$HOME/.ssh/id_ed25519.pub    # the only way to log in

WIFI_SSID='my network'
WIFI_PASSWORD='my password'                 # WPA2
WIFI_SSID2=                                 # optional second network, used when the first is out of reach
WIFI_PASSWORD2=
WIFI_COUNTRY=US                            # two-letter country code
WIFI_MAC=                                   # optional; empty makes a random one for this image
# Optional fixed address. Take one outside the range the router hands out. Empty: the router decides.
# It is used only on the two networks above; other networks hand out an address.
WIFI_ADDRESS=                               # for example 192.168.1.50/24
WIFI_GATEWAY=                               # address of the router, for example 192.168.1.1
WIFI_DNS="1.1.1.1 8.8.8.8"                  # used with a fixed address

# Optional: where inputs and images are kept. Default: build/ in this repository.
# DATA=/mnt/d/poco-m3
