# Mobile Hotspot Setup Guide

## Quick Setup for Mobile Hotspot

When using your phone's mobile hotspot, follow these steps:

### Step 1: Connect Your Computer to Mobile Hotspot
1. Turn on mobile hotspot on your phone
2. Connect your computer to the hotspot (via WiFi)

### Step 2: Find Your Computer's IP Address

**Windows:**
1. Open Command Prompt or PowerShell
2. Run: `ipconfig`
3. Look for the WiFi adapter (usually shows "Wireless LAN adapter Wi-Fi")
4. Find the "IPv4 Address" - common examples:
   - `192.168.43.100` (Android hotspot)
   - `192.168.137.50` (Windows hotspot)
   - `192.168.x.x` (Other)

**Or use the helper script:**
- Windows: Double-click `find_ip.bat`
- macOS/Linux: Run `./find_ip.sh`

### Step 3: Update Flutter App with IP Address

**Method 1: Command Line (Recommended)**
```bash
cd mobile
flutter run --dart-define=API_BASE_URL=http://YOUR_IP_ADDRESS:5000
```

Example:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.43.100:5000
```

**Method 2: Update Default in Code**
Edit `lib/core/constants/api_config.dart`:
```dart
static const String baseUrl =
    String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.43.100:5000');
```

### Step 4: Start Backend Server
```bash
cd api
npm start
```

Make sure the server is running on port 5000.

### Step 5: Test Connection
1. Run your Flutter app
2. Try to login or create an account
3. If you get a timeout, double-check:
   - Both devices are on the same network (hotspot)
   - IP address is correct
   - Backend server is running
   - Firewall isn't blocking port 5000

## Common IP Address Ranges

- **Android Hotspot**: Usually `192.168.43.x`
- **iPhone Hotspot**: Usually `172.20.10.x`
- **Windows Hotspot**: Usually `192.168.137.x`

## Troubleshooting

**Still getting TimeoutException?**
1. Verify IP address: Run `ipconfig` again after connecting to hotspot
2. Check firewall: Windows Firewall might be blocking port 5000
3. Verify server is running: Check `http://YOUR_IP:5000` in browser
4. Try ping: From phone, ping the computer's IP address

**IP Address Changes?**
- Mobile hotspot IPs can change when you reconnect
- Always check the IP address after connecting to hotspot
- Consider using the command-line method for flexibility

