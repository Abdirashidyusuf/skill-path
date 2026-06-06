# SkillPath - Mobile Hotspot Runner (PowerShell)
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SkillPath - Mobile Hotspot Runner" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Find IP address from Wi-Fi adapter
Write-Host "Finding your computer's IP address..." -ForegroundColor Yellow
$ipConfig = ipconfig
$wifiAdapter = $ipConfig | Select-String -Pattern "Wireless LAN adapter Wi-Fi" -Context 0,10

if ($wifiAdapter) {
    $ipMatch = $wifiAdapter | Select-String -Pattern "IPv4 Address.*: (\d+\.\d+\.\d+\.\d+)" 
    if ($ipMatch) {
        $IP_ADDRESS = $ipMatch.Matches[0].Groups[1].Value
        Write-Host "Found IP Address: $IP_ADDRESS" -ForegroundColor Green
    } else {
        Write-Host "ERROR: Could not extract IP address." -ForegroundColor Red
        Write-Host "Please run: ipconfig" -ForegroundColor Yellow
        Write-Host "Look for 'Wireless LAN adapter Wi-Fi' - 'IPv4 Address'" -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "ERROR: Could not find Wi-Fi adapter." -ForegroundColor Red
    Write-Host "Please ensure you're connected to mobile hotspot." -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Check if backend is accessible
Write-Host "Checking if backend server is accessible..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://$IP_ADDRESS:5000" -TimeoutSec 2 -ErrorAction Stop
    Write-Host "Backend server is running!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Backend server might not be running!" -ForegroundColor Yellow
    Write-Host "Please start the backend server first:" -ForegroundColor Yellow
    Write-Host "  cd api" -ForegroundColor Cyan
    Write-Host "  npm start" -ForegroundColor Cyan
    Write-Host ""
    $continue = Read-Host "Continue anyway? (y/n)"
    if ($continue -ne "y") { exit 1 }
}

Write-Host ""
Write-Host "Starting Flutter app with API URL: http://$IP_ADDRESS:5000" -ForegroundColor Green
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Run Flutter with the IP address
$env:API_BASE_URL = "http://$IP_ADDRESS:5000"
flutter run --dart-define=API_BASE_URL=http://$IP_ADDRESS:5000

