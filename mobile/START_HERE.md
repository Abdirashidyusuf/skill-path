# 🚀 Quick Start Guide

## For Mobile Hotspot Setup (Physical Device)

### Super Easy Method ⚡

1. **Connect to Hotspot**
   - Turn on mobile hotspot on your phone
   - Connect your computer to the hotspot

2. **Start Backend** (in a separate terminal)
   ```bash
   cd api
   npm start
   ```

3. **Run the App** (Windows)
   - Double-click: `run_with_hotspot.bat`
   - OR right-click → "Run with PowerShell": `run_with_hotspot.ps1`

   That's it! The script automatically finds your IP and runs Flutter.

### What the Script Does

✅ Automatically finds your computer's IP address  
✅ Checks if backend server is running  
✅ Launches Flutter app with correct API URL  
✅ No manual configuration needed!

## For Android Emulator

Just run normally:
```bash
flutter run
```
(Uses default: `http://10.0.2.2:5000`)

## For iOS Simulator

Just run normally:
```bash
flutter run
```
(Uses default: `http://localhost:5000`)

## Troubleshooting

**TimeoutException?**
- Make sure both devices are on the same network (hotspot)
- Verify backend is running: Check `http://YOUR_IP:5000` in browser
- Check Windows Firewall isn't blocking port 5000

**IP Address Changed?**
- Just run the script again - it finds the new IP automatically!

**Need Help?**
- See `SETUP_HOTSPOT.md` for detailed guide
- See `QUICK_START.md` for quick reference

