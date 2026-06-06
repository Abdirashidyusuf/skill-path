#!/bin/bash

echo "========================================"
echo "SkillPath - Mobile Hotspot Runner"
echo "========================================"
echo ""

# Find IP address
echo "Finding your computer's IP address..."

if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    IP_ADDRESS=$(ifconfig | grep -A 1 "en0" | grep "inet " | awk '{print $2}' | grep -v "127.0.0.1")
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    IP_ADDRESS=$(ip addr show | grep "inet " | grep -v "127.0.0.1" | head -1 | awk '{print $2}' | cut -d/ -f1)
else
    echo "ERROR: Unsupported operating system"
    exit 1
fi

if [ -z "$IP_ADDRESS" ]; then
    echo "ERROR: Could not find IP address automatically."
    echo "Please check your network connection."
    exit 1
fi

echo "Found IP Address: $IP_ADDRESS"
echo ""

# Check if backend is accessible
echo "Checking if backend server is accessible..."
if curl -s --connect-timeout 2 "http://$IP_ADDRESS:5000" > /dev/null 2>&1; then
    echo "Backend server is running!"
else
    echo "WARNING: Backend server might not be running!"
    echo "Please start the backend server first:"
    echo "  cd api"
    echo "  npm start"
    echo ""
    read -p "Continue anyway? (y/n): " continue
    if [ "$continue" != "y" ]; then
        exit 1
    fi
fi

echo ""
echo "Starting Flutter app with API URL: http://$IP_ADDRESS:5000"
echo ""
echo "========================================"
echo ""

# Run Flutter with the IP address
flutter run --dart-define=API_BASE_URL=http://$IP_ADDRESS:5000

