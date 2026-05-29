# Flutter Power System App - Setup & Build Instructions

## Project Created Successfully! ✅

### Location
`/home/dips/Workspace/BTech Project Versions to Work/ForClaude/flutter_power_system`

### What's Included

#### Phase 1: Basic Initial UI (COMPLETE)
✅ Complete Flutter project structure
✅ Riverpod state management setup
✅ Theme system with all colors
✅ Core domain entities
✅ Main UI layout with:
   - Canvas with grid rendering
   - Component rendering
   - Left drawer (component palette)
   - Right drawer (simulation controls)
   - Top bar with menu
   - Status bar with output toggle
   - Output pane (collapsible)

### Directory Structure

```
flutter_power_system/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── presentation/
│   │   ├── screens/home_screen.dart
│   │   ├── widgets/
│   │   │   ├── canvas/
│   │   │   │   ├── canvas_widget.dart
│   │   │   │   ├── canvas_painter.dart
│   │   │   │   └── canvas_grid_painter.dart
│   │   │   ├── drawers/
│   │   │   │   ├── left_drawer_widget.dart
│   │   │   │   └── right_drawer_widget.dart
│   │   │   └── components/
│   │   │       ├── top_bar.dart
│   │   │       ├── status_bar.dart
│   │   │       └── output_pane.dart
│   │   └── providers/
│   │       ├── app_state_provider.dart
│   │       ├── ui_state_provider.dart
│   │       └── simulation_provider.dart
│   ├── domain/
│   │   └── entities/
│   │       ├── power_component.dart       # Generator, BusBar, Load, etc.
│   │       └── connection.dart
│   ├── data/
│   │   ├── datasources/
│   │   ├── repositories/
│   │   ├── models/
│   │   └── apis/
│   └── core/
│       ├── theme/app_theme.dart
│       ├── utils/constants.dart
│       ├── services/
│       └── extensions/
├── android/                               # Android native files
├── ios/                                   # iOS files (can be ignored for Android-only)
├── pubspec.yaml                           # Dependencies
├── README.md                              # Project documentation
└── SETUP.md                               # This file

```

### How to Run

#### Prerequisites
- Flutter SDK installed (3.0.0+)
- Dart SDK installed (comes with Flutter)
- Android SDK / Android Emulator or device
- VS Code with Flutter extension (recommended)

#### Build Steps

```bash
# Navigate to project
cd "/home/dips/Workspace/BTech Project Versions to Work/ForClaude/flutter_power_system"

# Install dependencies (may take 2-3 minutes first time)
flutter pub get

# Run on Android device/emulator
flutter run

# Or if you have multiple devices, select one:
flutter run -d <device_id>

# List available devices:
flutter devices
```

### Expected UI Layout

```
┌─────────────────────────────────────┐
│ ☰  🔌 Vidyutik Urja Prabaha      ☰  │  <- Top Bar
├─────────────────────────────────────┤
│                                      │
│  [Grid Background with dots]         │
│                                      │  <- Canvas Area
│  [Component Boxes - to be added]     │    (interactive, drag-enabled)
│                                      │
│  [Connection Lines - to be added]    │
│                                      │
├─────────────────────────────────────┤
│ Status: Ready                      ⬆  │  <- Status Bar
├─────────────────────────────────────┤

Drawers (currently hidden):
- Left Drawer: Component palette
- Right Drawer: Simulation controls
- Output Pane: Results display
```

### Current Features Working

✅ **UI Layout**
- Top bar with menu buttons
- Canvas area with white background
- Grid rendering with dots
- Collapsible drawers (animations ready)
- Status bar and output pane

✅ **State Management**
- Riverpod providers for app state
- UI state tracking
- Simulation state
- Component and connection tracking

✅ **Rendering**
- Canvas grid painter
- Component painter (rectangles with labels)
- Connection line painter

✅ **Drawer Interactions**
- Left drawer toggle button
- Right drawer toggle button
- Output pane toggle button
- Animated slide transitions

### Next Phase: Canvas Interactions (Phase 2)

The following will be implemented next:
1. Component dragging on canvas
2. Connection drawing (tap 2 components to connect)
3. Component selection and highlighting
4. Context card for component properties
5. Long-press for menu
6. Pinch zoom and two-finger pan
7. Right-click context menu

### Development Tips

#### Hot Reload
While running, press:
- `R` - Hot reload (quick changes)
- `r` - Hot restart (state reset)
- `q` - Quit

#### Debug
- Press `d` for device selection
- Press `w` for web (if enabled)
- Press `l` for landscape mode

#### Logs
```bash
# View live logs
flutter logs

# Verbose logs
flutter run -v
```

### Dependencies Added

```yaml
dependencies:
  riverpod: ^2.4.0                      # State management
  flutter_riverpod: ^2.4.0              # Flutter integration
  json_serializable: ^6.7.0             # Serialization
  http: ^1.1.0                          # API calls
  file_picker: ^5.5.0                   # File selection
  path_provider: ^2.1.0                 # File paths
  permission_handler: ^12.0.1           # Android permissions
  lottie: ^2.6.0                        # Animations
  vector_math: ^2.1.4                   # Math utilities
  logger: ^2.0.1                        # Logging
```

### Troubleshooting

#### "Command 'flutter' not found"
```bash
# Add Flutter to PATH
export PATH="$PATH:/path/to/flutter/bin"
```

#### "No device found"
```bash
# Start Android emulator first
emulator -avd <emulator_name>

# Or connect physical Android device with USB debugging enabled
adb devices
```

#### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

#### Grade errors
```bash
cd android
./gradlew clean
cd ..
flutter pub get
flutter run
```

### Project Metrics

- **Lines of Dart Code**: ~2000+
- **Number of Providers**: 3 (App, UI, Simulation)
- **Widgets**: 10+
- **UI Dimensions**: 440x860 (mobile-optimized)
- **Supported Zoom**: 0.5x to 3.0x

### Next Steps

1. **Component Interactions**
   - Implement drag-and-drop
   - Add component selection
   - Create context cards

2. **Connection Drawing**
   - Implement connection mode
   - Draw connection lines dynamically
   - Validate connections

3. **Backend Integration**
   - Set up Python Flask server
   - Create API endpoints
   - Integrate circuit calculations

4. **Advanced UI**
   - Results visualization
   - Progress indicators
   - Error handling dialogs

---

**Status**: Project ready for Phase 2 implementation
**Created**: 27 May 2026
**Version**: 1.0.0

For detailed architecture info, see README.md
