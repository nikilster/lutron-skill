#!/usr/bin/env bash
# Lutron Caseta control script
set -e

# Resolve paths relative to this script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG_DIR="${BASE_DIR}/config"

# Venv can be local to skill or in shared location
if [ -d "${BASE_DIR}/venv" ]; then
    VENV_DIR="${BASE_DIR}/venv"
elif [ -d "${HOME}/.openclaw/venvs/lutron" ]; then
    VENV_DIR="${HOME}/.openclaw/venvs/lutron"
else
    echo "Error: No lutron venv found. Run setup.sh first."
    exit 1
fi

if [ ! -f "$CONFIG_DIR/bridge.conf" ]; then
    echo "Error: Not configured. Run setup.sh first."
    exit 1
fi

BRIDGE_IP=$(cat "$CONFIG_DIR/bridge.conf")

source "$VENV_DIR/bin/activate"

python3 << EOF
import asyncio
import sys
from pylutron_caseta.smartbridge import Smartbridge

BRIDGE_IP = "$BRIDGE_IP"
KEYFILE = "$CONFIG_DIR/caseta-key.pem"
CERTFILE = "$CONFIG_DIR/caseta-cert.pem"
CA_CERTS = "$CONFIG_DIR/caseta-ca.pem"

async def main():
    args = "$@".split()
    if not args:
        print("Usage: lutron.sh list | <device_id> [brightness] | all <brightness>")
        return

    bridge = Smartbridge.create_tls(BRIDGE_IP, keyfile=KEYFILE, certfile=CERTFILE, ca_certs=CA_CERTS)
    await bridge.connect()

    cmd = args[0]

    if cmd == "list":
        for device_id, device in bridge.get_devices().items():
            if device.get('zone'):
                state = device.get('current_state', '?')
                print(f"{device_id}: {device['name']} ({state}%)")

    elif cmd == "all":
        brightness = int(args[1]) if len(args) > 1 else 0
        for device_id, device in bridge.get_devices().items():
            if device.get('zone'):
                await bridge.set_value(device_id, brightness)
        print(f"All lights set to {brightness}%")

    else:
        device_id = cmd
        if len(args) >= 2:
            brightness = int(args[1])
            await bridge.set_value(device_id, brightness)
            devices = bridge.get_devices()
            name = devices.get(device_id, {}).get('name', device_id)
            print(f"{name} set to {brightness}%")
        else:
            devices = bridge.get_devices()
            if device_id in devices:
                d = devices[device_id]
                print(f"{d['name']}: {d.get('current_state', '?')}%")
            else:
                print(f"Device {device_id} not found")

    await bridge.close()

asyncio.run(main())
EOF
