#!/bin/bash

echo "========================================"
echo "Finding Your Computer's IP Address"
echo "========================================"
echo ""
echo "This will show all IPv4 addresses on your computer."
echo "Look for the one connected to your mobile hotspot."
echo ""
echo "Common hotspot IP ranges:"
echo "  - 192.168.43.x (Android hotspot)"
echo "  - 192.168.137.x (Windows hotspot)"
echo "  - 192.168.x.x (Other hotspots)"
echo ""
echo "========================================"
echo ""

# For macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    ifconfig | grep "inet " | grep -v 127.0.0.1
# For Linux
else
    ip addr show | grep "inet " | grep -v 127.0.0.1
fi

echo ""
echo "========================================"
echo ""
echo "Copy the IP address above and use it like this:"
echo "  flutter run --dart-define=API_BASE_URL=http://YOUR_IP:5000"
echo ""

