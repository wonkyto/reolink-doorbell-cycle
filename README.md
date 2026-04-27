# reolink-doorbell-cycle

Automatically power-cycles a Reolink doorbell via PoE when it stops responding to pings, using the UniFi Network API.

## How it works

`bin/cycle-doorbell.sh` pings the doorbell IP. If it doesn't respond, it sends a PUT to the UniFi controller to turn PoE off on the doorbell's switch port, waits 15 seconds, then turns it back on. Only the target port is affected — UniFi merges the single-port update rather than replacing all port settings.

## Prerequisites

- `bash`, `curl`, `ping` (standard on Linux/macOS)
- A UniFi switch with PoE powering the doorbell
- A UniFi API key

## Setup: finding your configuration values

Edit the variables at the top of `bin/cycle-doorbell.sh`. Here's how to find each one.

### CONTROLLER

The URL of your UniFi controller — e.g. `https://192.168.1.219` or `https://unifi.local`.

### API_KEY

In the UniFi web UI: **Settings → Control Plane → Integrations → API Keys** → create a new key.

### SITE

Almost always `default`. Visible in the URL when browsing the UniFi UI: `.../network/s/<site>/...`

### DEVICE_ID and PORT_IDX

Run this to list your switches and their IDs (requires `jq`):

```bash
curl -sk -H "X-API-Key: $API_KEY" \
  "$CONTROLLER/proxy/network/api/s/default/stat/device" \
  | jq -r '.data[] | "\(.name) — id: \(._id)"'
```

Then list ports on your switch to find which port the doorbell is on:

```bash
curl -sk -H "X-API-Key: $API_KEY" \
  "$CONTROLLER/proxy/network/api/s/default/stat/device" \
  | jq -r --arg id "YOUR_DEVICE_ID" '
      .data[] | select(._id == $id) | .port_table[] |
      "port \(.port_idx): \(.name) — ip: \(.last_connection.ip // "no ip")"
    '
```

### DOORBELL_IP

The IP of the doorbell — visible in the port listing above, or in UniFi's client list.

## Deployment

Run manually:

```bash
bash bin/cycle-doorbell.sh
```

Or via cron — for example, every 5 minutes:

```
*/5 * * * * /path/to/bin/cycle-doorbell.sh >> /var/log/doorbell-cycle.log 2>&1
```
