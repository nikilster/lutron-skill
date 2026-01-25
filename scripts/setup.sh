#!/usr/bin/env bash
# Lutron Caseta Smart Bridge Pro pairing script
set -e

BRIDGE_IP="${1:-}"
VENV_DIR="${HOME}/.clawdbot/venvs/lutron"
CREDS_DIR="${HOME}/.clawdbot/lutron"

if [ -z "$BRIDGE_IP" ]; then
    echo "Usage: setup.sh <bridge_ip>"
    echo "Find IP in: Lutron app → Settings → Advanced → Integration → Network Settings"
    exit 1
fi

echo "=== Lutron Caseta Setup ==="
echo "Bridge IP: $BRIDGE_IP"
echo

# Create directories
mkdir -p "$CREDS_DIR"

# Create/update venv
if [ ! -d "$VENV_DIR" ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv "$VENV_DIR"
fi

echo "Installing pylutron-caseta..."
source "$VENV_DIR/bin/activate"
pip install --quiet pylutron-caseta click xdg zeroconf

echo
echo "Starting pairing..."
echo ">>> PRESS THE BUTTON ON THE BACK OF YOUR BRIDGE <<<"
echo

python3 << EOF
import asyncio
from pylutron_caseta.pairing import async_pair

async def pair():
    data = await async_pair('$BRIDGE_IP')
    
    with open('$CREDS_DIR/caseta-key.pem', 'w') as f:
        f.write(data['key'])
    with open('$CREDS_DIR/caseta-cert.pem', 'w') as f:
        f.write(data['cert'])
    with open('$CREDS_DIR/caseta-ca.pem', 'w') as f:
        f.write(data['ca'])
    with open('$CREDS_DIR/bridge.conf', 'w') as f:
        f.write('$BRIDGE_IP')
    
    print("✓ Certificates saved to $CREDS_DIR")
    print("✓ Bridge IP saved")

asyncio.run(pair())
EOF

echo
echo "=== Setup complete! ==="
echo "Test with: lutron.sh list"
