# Silent Sentinel - Quick Run Script
# This script helps you run the app quickly

Write-Host "🚀 Silent Sentinel - Quick Run Script" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Clean build
Write-Host "Step 1: Cleaning previous builds..." -ForegroundColor Yellow
flutter clean
Write-Host "✓ Clean complete" -ForegroundColor Green
Write-Host ""

# Step 2: Get dependencies
Write-Host "Step 2: Getting dependencies..." -ForegroundColor Yellow
flutter pub get
Write-Host "✓ Dependencies installed" -ForegroundColor Green
Write-Host ""

# Step 3: Check for connected devices
Write-Host "Step 3: Checking for connected devices..." -ForegroundColor Yellow
flutter devices
Write-Host ""

# Step 4: Run the app
Write-Host "Step 4: Running the app in DEBUG mode..." -ForegroundColor Yellow
Write-Host "Note: Debug mode is faster to build than release mode" -ForegroundColor Cyan
Write-Host ""

flutter run

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "If the app failed to run, try:" -ForegroundColor Yellow
Write-Host "1. Ensure your phone is connected via USB" -ForegroundColor White
Write-Host "2. Enable USB debugging on your phone" -ForegroundColor White
Write-Host "3. Check that your phone has Android 8.0+ (API 26+)" -ForegroundColor White
Write-Host "4. Try running: flutter run --debug" -ForegroundColor White
