#!/usr/bin/env bash
# Power-cycle the home modem through the smart plug that powers it.
# The plug turns the modem off, then turns it back on after OFF_SECONDS.
# The plug runs that timer itself, so the modem comes back on even if
# this machine loses its connection.
set -euo pipefail

if [[ $# -gt 0 ]]; then
  echo "Usage: reboot-modem.sh (no arguments). Power-cycles the modem through the plug at 10.0.1.60." >&2
  exit 2
fi

if [[ ! -t 0 ]]; then
  echo "reboot-modem.sh: stdin is not a terminal. Run it by hand from a terminal." >&2
  exit 1
fi

PLUG_ADDRESS="http://10.0.1.60"
OFF_SECONDS=30

response=$(curl -sS --max-time 10 \
  "$PLUG_ADDRESS/rpc/Switch.Set?id=0&on=false&toggle_after=$OFF_SECONDS")

if [[ $response != *'"was_on"'* ]]; then
  echo "Unexpected reply from the plug: $response" >&2
  exit 1
fi

echo "Modem off. The plug turns it back on in ${OFF_SECONDS}s."
