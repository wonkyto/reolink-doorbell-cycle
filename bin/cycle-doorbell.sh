#!/bin/bash

CONTROLLER="https://YOUR_CONTROLLER_IP_OR_HOSTNAME"
API_KEY="YOUR_UNIFI_API_KEY"
SITE="default"
DEVICE_ID="YOUR_SWITCH_DEVICE_ID"
PORT_IDX=5
DOORBELL_IP="YOUR_DOORBELL_IP"
PING_COUNT=3
PING_TIMEOUT=2

echo "$(date): Checking doorbell at $DOORBELL_IP..."

if ping -c $PING_COUNT -W $PING_TIMEOUT "$DOORBELL_IP" > /dev/null 2>&1; then
    echo "$(date): Doorbell is online, nothing to do."
    exit 0
fi

echo "$(date): Doorbell not responding, cycling PoE on port $PORT_IDX..."

poe_set() {
    curl -s -k \
      -X PUT "$CONTROLLER/proxy/network/api/s/$SITE/rest/device/$DEVICE_ID" \
      -H "X-API-Key: $API_KEY" \
      -H "Content-Type: application/json" \
      -d "{\"port_overrides\": [{\"port_idx\": $PORT_IDX, \"poe_mode\": \"$1\"}]}" \
      > /dev/null
}

poe_set off
echo "$(date): Port off, waiting 15 seconds..."
sleep 15

poe_set auto
echo "$(date): Done. Doorbell rebooting, will take ~60 seconds to come back."
