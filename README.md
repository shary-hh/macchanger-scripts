# Linux MAC Randomizer

A simple set of scripts to automatically randomize your MAC address on Linux systems. This tool ensures that your MAC address is changed at boot time and every time a network interface connects or reconnects (using NetworkManager).

## Features

- **Automated MAC Changing**: Randomizes MAC addresses on system boot.
- **Network Event Trigger**: Re-randomizes MAC addresses when connecting to a new network or switching interfaces.
- **Easy Installation**: Includes a setup script to handle systemd services and NetworkManager dispatchers.
- **Privacy Oriented**: Helps prevent tracking based on hardware identifiers.

## Requirements

- Linux OS
- `macchanger` (can be installed via `sudo apt install macchanger` on Debian/Ubuntu)
- `NetworkManager` (common on most desktop distributions)
- Root privileges (`sudo`)

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/linux-mac-randomizer.git
   cd linux-mac-randomizer
   ```

2. Run the installation script:
   ```bash
   sudo ./setup_auto_mac.sh
   ```

The script will:
- Copy `change_mac.sh` to `/usr/local/bin/`.
- Create a systemd service to run at boot.
- Create a NetworkManager dispatcher script to run on network events.

## Usage

Once installed, everything is automatic. However, you can manually trigger a MAC change for a specific interface:

```bash
sudo change_mac.sh eno1
```

If no interface is provided, the script will attempt to detect the primary physical interface.

## Logs

You can monitor MAC change events in:
`/var/log/macchanger_events.log`

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
