# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This is a single-script utility that automatically power-cycles a Reolink doorbell camera via PoE (Power over Ethernet) when it stops responding to pings. It uses the UniFi Network API to toggle the PoE state of a specific switch port.

## How It Works

`bin/cycle-doorbell.sh` runs as a health check:
1. Pings the doorbell at `DOORBELL_IP`
2. If ping fails, PUTs `poe_mode: "off"` for just that port to the UniFi API, waits 15 seconds, then PUTs `poe_mode: "auto"` to restore power

UniFi merges single-port updates rather than replacing the full port list, so no other ports are affected.

## Configuration

All configuration is at the top of the script:
- `CONTROLLER` — UniFi controller HTTPS URL
- `API_KEY` — UniFi API key
- `DEVICE_ID` — UniFi switch device ID
- `PORT_IDX` — switch port index for the doorbell
- `DOORBELL_IP` — IP to ping

No dependencies beyond `bash`, `ping`, and `curl`.

## Running

```bash
# Run manually
bash bin/cycle-doorbell.sh

# Typical deployment: cron job running every few minutes
*/5 * * * * /path/to/bin/cycle-doorbell.sh >> /var/log/doorbell-cycle.log 2>&1
```
