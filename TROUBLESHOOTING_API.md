# API Connection Troubleshooting Guide

## Error: TimeoutException when connecting to API

If you're seeing this error:
```
❌ API Error [POST http://10.0.2.2:5000/api/users/login]: TimeoutException
```

This means the Flutter app cannot connect to the backend server.

## Quick Fix Steps

### 1. Start the Backend Server

**Open a new terminal/command prompt and run:**

```bash
cd api
npm install  # Only needed first time
npm start
```

Or for development with auto-reload:
```bash
npm run dev
```

You should see:
```
Server running on port 5000
```

### 2. Verify Server is Running

Open your browser and go to:
- `http://localhost:5000` (should show: `{"message":"IT Skill Tracker API running"}`)

### 3. Check Your Network Setup

**For Android Emulator:**
- The app uses `http://10.0.2.2:5000` by default
- This is correct for Android emulator
- Make sure the backend is running on your computer

**For Physical Device:**
- You need to use your computer's IP address
- Find your IP: Run `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
- Look for your Wi-Fi adapter's IPv4 address (e.g., `192.168.1.100`)
- Run Flutter with: 
  ```bash
  flutter run --dart-define=API_BASE_URL=http://YOUR_IP:5000
  ```

**For iOS Simulator:**
- Use `http://localhost:5000` (default)
- Or run with: 
  ```bash
  flutter run --dart-define=API_BASE_URL=http://localhost:5000
  ```

### 4. Check MongoDB Connection

Make sure MongoDB is running and the connection string in `api/.env` is correct.

### 5. Common Issues

**Issue: "Cannot connect to server"**
- ✅ Backend server is not running → Start it with `npm start` in the `api` folder
- ✅ Wrong port → Check that server is on port 5000
- ✅ Firewall blocking → Allow port 5000 in firewall settings

**Issue: "Connection timeout"**
- ✅ Server is running but not accessible → Check network configuration
- ✅ Using physical device → Use computer's IP address, not localhost
- ✅ Different network → Make sure device and computer are on same network

**Issue: "CORS error" (if using web)**
- ✅ Backend CORS is already configured, but check if server is running

## Testing the API

Once the server is running, test it:

```bash
# Test health endpoint
curl http://localhost:5000

# Should return: {"message":"IT Skill Tracker API running"}
```

## Still Having Issues?

1. Check the backend server console for errors
2. Verify MongoDB is running and connected
3. Check that port 5000 is not being used by another application
4. Try restarting both the backend server and Flutter app

