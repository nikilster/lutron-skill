---
name: lutron-caseta
description: Control Lutron Caseta lights via Smart Bridge Pro. Use for turning lights on/off, dimming, and discovering devices. Requires Smart Bridge Pro with Telnet Support enabled.
---

# Lutron Caseta

Control Lutron Caseta smart lighting through the local LEAP protocol.

## Requirements

- **Lutron Caseta Smart Bridge Pro** (not regular Smart Bridge)
- **Telnet Support enabled** in Lutron app: Settings → Advanced → Integration → Telnet Support ON
- Python 3.8+

## Quick Start

### First-time setup (pairing)

```bash
{baseDir}/scripts/setup.sh <bridge_ip>
```

This will:
1. Create a Python venv at `~/.clawdbot/venvs/lutron`
2. Install `pylutron-caseta`
3. Start pairing — **press the button on the back of the bridge** when prompted
4. Save certificates to `~/.clawdbot/lutron/`

Find the bridge IP in: Lutron app → Settings → Advanced → Integration → Network Settings

### Control lights

```bash
# List all devices
{baseDir}/scripts/lutron.sh list

# Set brightness (0-100)
{baseDir}/scripts/lutron.sh <device_id> <brightness>

# Examples
{baseDir}/scripts/lutron.sh 12 50    # Device 12 to 50%
{baseDir}/scripts/lutron.sh 6 0      # Device 6 off
{baseDir}/scripts/lutron.sh 11 100   # Device 11 full
```

### All lights on/off

```bash
{baseDir}/scripts/lutron.sh all 0     # All off
{baseDir}/scripts/lutron.sh all 100   # All on
```

## Configuration

Credentials stored in `~/.clawdbot/lutron/`:
- `caseta-key.pem` - Private key
- `caseta-cert.pem` - Client certificate  
- `caseta-ca.pem` - CA certificate
- `bridge.conf` - Bridge IP address

## Troubleshooting

**"Connection refused"** — Check bridge IP, ensure Telnet Support is ON

**"Certificate error"** — Re-run setup.sh to re-pair

**Bridge not found** — Check Lutron app → Network Settings for correct IP
