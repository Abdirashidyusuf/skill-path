# Quick Start - Mobile Hotspot Setup

## Your Current IP Address
Based on your network configuration, your computer's IP address is likely:
**`192.168.231.15`**

⚠️ **Note**: This IP may change when you reconnect to the hotspot. Always check with `ipconfig` after connecting.

## Quick Steps

### 1. Connect to Mobile Hotspot
- Turn on mobile hotspot on your phone
- Connect your computer to the hotspot via WiFi

### 2. Find Your IP (if needed)
```powershell
ipconfig
```
Look for "Wireless LAN adapter Wi-Fi" -> "IPv4 Address"

### 3. Start Backend Server
```bash
cd api
npm start
```

### 4. Run Flutter App with Your IP
```bash
cd mobile
flutter run --dart-define=API_BASE_URL=http://192.168.231.15:5000
```

Replace `192.168.231.15` with your actual IP address if different.

## Alternative: Update Default IP

If your IP address is stable, you can update the default in code:

Edit `lib/core/constants/api_config.dart`:
```dart
static const String baseUrl =
    String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.231.15:5000');
```

Then just run:
```bash
flutter run
```

## Verify Connection

1. Make sure backend is running: Check `http://192.168.231.15:5000` in browser
2. Should see: `{"message":"IT Skill Tracker API running"}`
3. If not accessible, check Windows Firewall settings

