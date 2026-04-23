#!/bin/bash

# Linux MAC Randomizer - change_mac.sh
# Script to change MAC address using macchanger
# Usage: sudo ./change_mac.sh [interface]

# Ensure the script is run as root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

# Detect primary interface if not provided
INTERFACE=$1
if [ -z "$INTERFACE" ]; then
    # Look for the first physical interface (ethernet or wifi)
    for iface in /sys/class/net/*; do
        if [ -e "$iface/device" ]; then
            INTERFACE=$(basename "$iface")
            break
        fi
    done
fi

if [ -z "$INTERFACE" ]; then
    echo "Error: No active network interface detected."
    exit 1
fi

echo "Changing MAC address for interface: $INTERFACE"

# Bring interface down
/usr/sbin/ip link set dev "$INTERFACE" down
if [ $? -ne 0 ]; then
    echo "Error: Could not bring $INTERFACE down. Is it in use or correct?"
    exit 1
fi

# Change MAC address
/usr/bin/macchanger -r "$INTERFACE"

# Bring interface up
/usr/sbin/ip link set dev "$INTERFACE" up

echo "MAC address change complete for $INTERFACE."
echo "Current status:"
/usr/bin/macchanger -s "$INTERFACE"
