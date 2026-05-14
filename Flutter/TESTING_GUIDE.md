# Flutter UI Testing Guide
## Vidyutik Urja Prabaha Mobile App - Phase 1

---

## Prerequisites

### System Requirements
- Flutter SDK 3.0+ installed
- Dart SDK (comes with Flutter)
- Android SDK (for Android testing) OR Xcode (for iOS testing)
- A device or emulator to run the app

### Installation Steps

#### 1. Install Flutter (if not already installed)

**Windows:**
```bash
# Download Flutter from https://flutter.dev/docs/get-started/install/windows
# Extract to a location, e.g., C:\flutter
# Add to PATH: C:\flutter\bin

# Verify installation
flutter --version
dart --version
```

**macOS:**
```bash
# Using Homebrew
brew install flutter

# Or download manually from https://flutter.dev/docs/get-started/install/macos
# Add to PATH in ~/.zshrc or ~/.bash_profile:
export PATH="$HOME/flutter/bin:$PATH"

# Verify
flutter --version
```

**Linux:**
```bash
# Install dependencies
sudo apt-get install -y git curl clang cmake ninja-build pkg-config libgtk-3-dev

# Download and extract Flutter
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.x.x-stable.tar.xz
tar xf flutter_linux_3.x.x-stable.tar.xz

# Add to PATH in ~/.bashrc:
export PATH="$HOME/flutter/bin:$PATH"

# Verify
flutter --version
```

#### 2. Set Up Android Emulator or iOS Simulator

**Android:**
```bash
# Install Android Studio
# Or use command-line tools

# Create emulator
flutter emulators --create --name test_device

# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch test_device
```

**iOS (macOS only):**
```bash
# Open iOS Simulator
open -a Simulator

# Or use command line
xcrun simctl create test_device "iPhone 14" "com.apple.CoreSimulator.CoreSimulatorVersion-com.apple.CoreSimulator.CoreSimulatorVersion-iPad-6-3"
```

---

## Testing Steps

### Step 1: Navigate to Flutter Project
```bash
cd "BTech Project Versions to Work/BTechProject/Flutter"
```

### Step 2: Get Dependencies
```bash
flutter pub get
```

### Step 3: Check Device Connection
```bash
flutter devices
```

Expected output:
```
2 connected devices:

Android emulator (mobile) • emulator-5554 • android-x86 • Android 12 (API 31) (emulator)
iPhone 14 Pro (mobile)   • B2E1A2D4-... • ios         • iOS 16.x
```

### Step 4: Run the App
```bash
# On connected device/emulator
flutter run

# Or specify device
flutter run -d emulator-5554

# With verbose logging
flutter run -v
```

### Step 5: Build APK (for Android)
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Output location: build/app/outputs/flutter-apk/app-release.apk
```

---

## Testing Checklist

### UI Layout
- [ ] App launches without errors
- [ ] Top app bar visible with zoom controls
- [ ] Left drawer icon visible
- [ ] Settings/info icon visible in top right
- [ ] Canvas visible in center
- [ ] Bottom status bar visible
- [ ] Status text displays "Ready"

### Left Drawer (Menu)
- [ ] Tap menu icon to open drawer
- [ ] See "Add Component" section
- [ ] See all 7 component buttons:
  - [ ] Generator (green)
  - [ ] BusBar (blue)
  - [ ] Load (orange)
  - [ ] Transmission-Line (purple)
  - [ ] Transformer (red)
  - [ ] Wind-Generator (cyan)
  - [ ] Solar-PV (yellow)
- [ ] Drawer closes when tapping outside
- [ ] Drawer closes when tapping back button

### Canvas & Components
- [ ] Tap "Generator" → component appears on canvas
- [ ] Tap "BusBar" → another component appears
- [ ] Components have different colors
- [ ] Each component shows a label below it
- [ ] Grid visible in background
- [ ] Grid adapts when zoomed

### Component Interactions
- [ ] **Tap component** → highlights with border
- [ ] **Long press + drag** → moves component
- [ ] **Tap component again** → deselects
- [ ] **Right swipe on component** → shows delete option
- [ ] **Tap delete** → removes component from canvas

### Zoom & Pan
- [ ] **Zoom In button** → components get larger
- [ ] **Zoom Out button** → components get smaller
- [ ] **Reset button** → zoom back to 1.0x
- [ ] Zoom range: 0.5x to 3.0x
- [ ] **Two-finger pinch** → zoom in/out (if supported)
- [ ] **Swipe on canvas** → pans/moves view
- [ ] Grid spacing adapts with zoom

### Right Panel (Properties)
- [ ] Drawer icon on right opens properties panel
- [ ] When component selected, show:
  - [ ] Component name
  - [ ] Component ID
  - [ ] Position (X, Y)
  - [ ] Component type
- [ ] Properties update when selecting different component
- [ ] Panel closes when tapping outside

### Connections (Visual Only)
- [ ] Tap component A then component B → draws line
- [ ] Line connects centers of components
- [ ] Line has smooth curves (bezier)
- [ ] Line width scales with zoom
- [ ] Multiple connections visible

### Bottom Status Bar
- [ ] Shows current status
- [ ] Updates when adding components
- [ ] Shows selection info
- [ ] Shows zoom level

### Performance
- [ ] App runs smoothly (60 FPS)
- [ ] No lag when adding components
- [ ] No lag when dragging
- [ ] No lag when zooming
- [ ] No crashes after multiple operations

---

## Common Issues & Fixes

### Issue 1: Flutter command not found
```bash
# Solution: Add Flutter to PATH
export PATH="$HOME/flutter/bin:$PATH"
source ~/.bashrc  # or ~/.zshrc for macOS
```

### Issue 2: No device found
```bash
# Solution: Check connected devices
flutter doctor
adb devices  # for Android

# If emulator doesn't appear:
flutter emulators --launch emulator_name
```

### Issue 3: Dependencies not resolving
```bash
# Solution: Clean and rebuild
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

### Issue 4: Build fails with gradle error
```bash
# Solution: Clean Android build
cd android
./gradlew clean
cd ..
flutter run
```

### Issue 5: Hot reload not working
```bash
# Stop and restart
Ctrl+C (or Cmd+C on Mac)
flutter run
```

---

## Testing on Different Devices

### Android Devices
```bash
# Real device via USB
flutter devices
flutter run -d device_id

# Emulator
flutter run -d emulator-5554
```

### iOS Devices (macOS only)
```bash
# Real device (requires provisioning)
flutter run -d device_id

# Simulator
open -a Simulator
flutter run
```

### Web Testing (Optional)
```bash
# Enable web support
flutter config --enable-web

# Run on web
flutter run -d chrome
```

---

## Performance Profiling

```bash
# Run with performance overlay
flutter run --profile

# Check frame rendering
flutter run --verbose

# Use Android Profiler (Android Studio)
# or Xcode Instruments (macOS)
```

---

## Testing Features Individually

### Test 1: Component Addition
1. Open left drawer
2. Tap "Generator" button
3. Verify component appears
4. Repeat 5-10 times
5. Verify all appear without errors

### Test 2: Dragging
1. Add a component
2. Long press on component
3. Drag in different directions
4. Verify component follows finger
5. Release and verify final position

### Test 3: Zoom Operations
```
Initial state (zoom = 1.0)
  ↓
Tap zoom in 3 times (1.0 → 1.1 → 1.2 → 1.3)
  ↓
Verify components scaled
  ↓
Tap zoom out 3 times (1.3 → 1.2 → 1.1 → 1.0)
  ↓
Verify back to original size
  ↓
Tap reset (instant to 1.0)
```

### Test 4: Connection Creation
1. Add 2 components
2. Tap component A
3. Tap component B
4. Verify line appears between them
5. Verify line scales with zoom

### Test 5: Properties Panel
1. Open right drawer
2. Tap component
3. Verify properties show
4. Tap different component
5. Verify properties update

---

## Debugging

### Enable Verbose Logging
```bash
flutter run -v
```

### Check App Logs
```bash
# Android
adb logcat | grep flutter

# iOS
log stream --predicate 'process=="flutter"' --level debug
```

### Use Flutter DevTools
```bash
flutter pub global activate devtools
devtools

# Then in another terminal while app is running
flutter run
# DevTools will open at http://localhost:9100
```

---

## Expected Behavior Summary

| Action | Expected Result |
|--------|-----------------|
| App launch | UI loads, canvas visible |
| Add component | Component appears at center |
| Tap component | Highlights with border, properties show |
| Drag component | Moves smoothly with finger |
| Zoom in | Components appear larger, grid adapts |
| Zoom out | Components appear smaller |
| Pan canvas | View shifts, components move off-screen |
| Delete component | Component disappears |
| Connect two | Line drawn between centers |

---

## Next Steps

Once UI testing is complete:
1. ✅ **Phase 1 Complete** - UI fully functional
2. ➡️ **Phase 2** - Backend API setup
3. ➡️ **Phase 3** - Backend integration

---

## Support

If you encounter issues:
1. Check Flutter version: `flutter --version`
2. Run doctor: `flutter doctor`
3. Check device connection: `flutter devices`
4. Review console output for errors
5. Try clean build: `flutter clean && flutter pub get`

Happy testing! 🚀
