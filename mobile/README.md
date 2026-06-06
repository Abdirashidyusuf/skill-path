# mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## API Configuration

The app connects to a backend API. Configure the API URL based on your setup:

- **Android Emulator**: `http://10.0.2.2:5000` (default)
- **iOS Simulator**: `http://localhost:5000`
- **Physical Device (Mobile Hotspot)**: Use your computer's IP address
- **Web**: `http://localhost:5000`

## 🚀 Quick Start with Mobile Hotspot

### Easiest Way (Automated Script)

**Windows:**
1. Connect your computer to your phone's mobile hotspot
2. Double-click `run_with_hotspot.bat` (or right-click → Run with PowerShell)
3. The script will automatically:
   - Find your computer's IP address
   - Check if backend is running
   - Launch Flutter with the correct IP

**PowerShell (Alternative):**
```powershell
.\run_with_hotspot.ps1
```

**macOS/Linux:**
```bash
chmod +x run_with_hotspot.sh
./run_with_hotspot.sh
```

### Manual Setup

**Step 1: Find Your IP Address**

**Windows:**
```powershell
ipconfig
```
Look for "Wireless LAN adapter Wi-Fi" → "IPv4 Address"

**macOS/Linux:**
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

**Step 2: Start Backend Server**
```bash
cd api
npm start
```

**Step 3: Run Flutter App**
```bash
cd mobile
flutter run --dart-define=API_BASE_URL=http://YOUR_IP_ADDRESS:5000
```

Replace `YOUR_IP_ADDRESS` with the IP you found in Step 1.

### Helper Scripts

- `run_with_hotspot.bat` - Windows batch script (auto-finds IP)
- `run_with_hotspot.ps1` - PowerShell script (more reliable)
- `run_with_hotspot.sh` - macOS/Linux script
- `find_ip.bat` / `find_ip.sh` - Quick IP finder scripts

See `SETUP_HOTSPOT.md` for detailed instructions.

## Troubleshooting

### TimeoutException Error

If you encounter a `TimeoutException` when trying to login or create an account:

**Problem**: The phone/emulator and computer are on different networks, so the app cannot reach the backend server.

**Solution**: 
1. Ensure both your phone and computer are on the same network
2. For physical devices, connect your computer to the same WiFi network as your phone
3. Alternatively, use mobile hotspot: connect your computer to your phone's mobile hotspot
4. Verify the backend server is running on the correct port (default: 5000)
5. Check that the API URL in `api_config.dart` matches your setup

**Example**: If your computer and phone were on different networks, connecting the computer to the mobile hotspot (same network as the phone) will resolve the timeout issue.