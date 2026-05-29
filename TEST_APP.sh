#!/bin/bash

echo "════════════════════════════════════════════════════"
echo "  Flutter Power System App - Quick Test Script"
echo "════════════════════════════════════════════════════"
echo ""

# Step 1: Check Flutter installation
echo "📦 Step 1: Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Please install Flutter first."
    exit 1
fi
echo "✅ Flutter is installed"
echo ""

# Step 2: Check devices
echo "📱 Step 2: Checking for connected devices/emulators..."
flutter devices
echo ""

read -p "Press Enter after ensuring an emulator/device is running..."
echo ""

# Step 3: Clean and build
echo "🧹 Step 3: Cleaning project..."
flutter clean
echo "✅ Clean complete"
echo ""

echo "📥 Step 4: Getting dependencies..."
flutter pub get
echo "✅ Dependencies installed"
echo ""

# Step 5: Run app
echo "🚀 Step 5: Running app on emulator..."
echo "   (If it's your first time, this may take 2-3 minutes)"
echo "   (Watch the emulator window for the app to load)"
echo ""
flutter run -v

echo ""
echo "════════════════════════════════════════════════════"
echo "  Test Complete!"
echo "════════════════════════════════════════════════════"
echo ""
echo "While app is running, you can:"
echo "  r  → Hot reload"
echo "  R  → Hot restart"
echo "  h  → Help"
echo "  q  → Quit"
