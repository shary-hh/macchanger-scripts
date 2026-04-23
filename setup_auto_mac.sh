#!/bin/bash

# Script to set up automatic MAC changing at boot and on network events
# Usage: sudo ./setup_auto_mac.sh

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

# Check if macchanger is installed
if ! command -v macchanger &> /dev/null; then
    echo "Error: macchanger is not installed. Please install it with: sudo apt install macchanger"
    exit 1
fi

SCRIPT_NAME="change_mac.sh"
SCRIPT_DIR="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
SCRIPT_SOURCE_PATH="$SCRIPT_DIR/$SCRIPT_NAME"
SCRIPT_DEST_PATH="/usr/local/bin/$SCRIPT_NAME"
SERVICE_PATH="/etc/systemd/system/macchanger.service"
DISPATCHER_PATH="/etc/NetworkManager/dispatcher.d/99-macchanger"

# Ensure the source script is executable
chmod +x "$SCRIPT_SOURCE_PATH"

echo "Copying script to $SCRIPT_DEST_PATH..."
cp "$SCRIPT_SOURCE_PATH" "$SCRIPT_DEST_PATH"
chmod +x "$SCRIPT_DEST_PATH"

echo "Creating systemd service at $SERVICE_PATH..."

cat <<EOF > "$SERVICE_PATH"
[Unit]
Description=Change MAC address at boot
Wants=network-pre.target
Before=network-pre.target NetworkManager.service
DefaultDependencies=no

[Service]
Type=oneshot
ExecStart=$SCRIPT_DEST_PATH
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

echo "Creating NetworkManager dispatcher script at $DISPATCHER_PATH..."

cat <<EOF > "$DISPATCHER_PATH"
#!/bin/bash

INTERFACE=\$1
ACTION=\$2

# Only run for physical interfaces and on 'up' or 'pre-up' events
if [[ "\$ACTION" == "up" || "\$ACTION" == "pre-up" ]]; then
    # Avoid loop: check if it's a virtual interface
    if [[ "\$INTERFACE" == "lo" || "\$INTERFACE" == vnet* || "\$INTERFACE" == docker* || "\$INTERFACE" == br* ]]; then
        exit 0
    fi
    
    echo "\$(date): Triggering MAC change for \$INTERFACE on \$ACTION" >> /var/log/macchanger_events.log
    $SCRIPT_DEST_PATH "\$INTERFACE" >> /var/log/macchanger_events.log 2>&1
fi
EOF

chmod +x "$DISPATCHER_PATH"
chown root:root "$DISPATCHER_PATH"

echo "Reloading systemd daemon..."
systemctl daemon-reload

echo "Enabling macchanger service..."
systemctl enable macchanger.service

echo "Starting macchanger service to verify..."
systemctl start macchanger.service

echo "Setup complete."
echo "The MAC address will be changed on every boot and when network interfaces connect."
echo "Logs can be found at /var/log/macchanger_events.log"
