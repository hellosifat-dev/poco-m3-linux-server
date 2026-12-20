# Copy to config.sh (ignored by git) and fill in. The finished images contain these values:
# do not share them.

SERVER_HOSTNAME=pocom3
SERVER_USER=admin1                          # gets sudo and docker without a password
SERVER_TIMEZONE=Etc/UTC
SSH_PUBLIC_KEY=$HOME/.ssh/id_ed25519.pub    # the only way to log in

WIFI_SSID='my network'
WIFI_PASSWORD='my password'                 # WPA2
WIFI_COUNTRY=US                             # two-letter country code
WIFI_MAC=                                   # optional; empty makes a random one for this image
WIFI_ADDRESS=                               # optional; address to ask the router for

# Optional: where inputs and images are kept. Default: build/ in this repository.
# DATA=/mnt/d/poco-m3
