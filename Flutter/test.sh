#!/bin/bash
# Flutter App Quick Setup & Test Script
# Vidyutik Urja Prabaha - Phase 1

echo "╔════════════════════════════════════════════════════════════╗"
echo "║     Flutter UI Testing - Vidyutik Urja Prabaha           ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Please install Flutter first:"
    echo "   https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -1)"
echo ""

# Navigate to project
cd "$(dirname "$0")" || exit 1
echo "📁 Project: $(pwd)"
echo ""

# Step 1: Get dependencies
echo "📦 Step 1: Getting dependencies..."
flutter pub get
if [ $? -ne 0 ]; then
    echo "❌ Failed to get dependencies"
    exit 1
fi
echo "✅ Dependencies installed"
echo ""

# Step 2: Check devices
echo "📱 Step 2: Checking connected devices..."
flutter devices
if [ $? -ne 0 ]; then
    echo "⚠️  No devices found. Start an emulator or connect a device."
    exit 1
fi
echo ""

# Step 3: Run app
echo "🚀 Step 3: Launching app..."
echo ""
flutter run

echo ""
echo "✅ Testing complete!"
