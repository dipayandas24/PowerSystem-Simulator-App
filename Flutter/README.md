# Vidyutik Urja Prabaha - Flutter Mobile App

Power System Load Flow and Fault Analysis Application - Flutter Frontend

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── component.dart                # Component data model
│   ├── connection.dart                # Connection data model
│   └── circuit.dart                   # Circuit data model
├── providers/
│   ├── circuit_provider.dart          # Circuit state management
│   ├── zoom_pan_provider.dart         # Zoom/Pan state management
│   └── app_provider.dart              # App-level state
├── screens/
│   ├── home_screen.dart               # Main circuit editor screen
│   ├── results_screen.dart            # Simulation results screen (TODO)
│   └── settings_screen.dart           # Settings screen (TODO)
├── widgets/
│   ├── circuit_canvas.dart            # Canvas with gesture handling
│   ├── circuit_painter.dart           # Custom painter for rendering
│   ├── left_drawer.dart               # Component selection menu
│   ├── right_panel.dart               # Properties panel
│   ├── top_bar.dart                   # Top app bar with zoom controls
│   └── bottom_status_bar.dart         # Status bar
└── utils/
    └── constants.dart                 # App constants (TODO)
```

## Features Implemented (Phase 1)

### ✅ UI Components
- [x] Top App Bar with zoom controls
- [x] Left Drawer for component selection
- [x] Right Panel for component properties
- [x] Bottom Status Bar
- [x] Canvas area with grid

### ✅ Canvas & Drawing
- [x] Custom canvas painter with grid
- [x] Component rendering with different sizes per type
- [x] Connection line drawing with bezier curves
- [x] Component selection highlighting

### ✅ Gestures & Interaction
- [x] Component selection (tap)
- [x] Component dragging (long press + drag)
- [x] Pan functionality (swipe)
- [x] Zoom controls (buttons)

### ✅ State Management
- [x] Provider-based state management
- [x] Circuit management (add/delete/select components)
- [x] Zoom/Pan state tracking
- [x] App UI state (drawer, panels)

### ✅ Data Models
- [x] Component model with type-specific sizes
- [x] Connection model
- [x] Circuit model with component/connection management
- [x] Serialization support (JSON)

## Getting Started

### Prerequisites
- Flutter SDK 3.0.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / Xcode for mobile development

### Installation

1. Navigate to the Flutter project directory:
```bash
cd Flutter
```

2. Get dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
# For development
flutter run

# For release
flutter build apk
flutter build ios
```

## Component Types

| Type | Display Name | Color | Icon |
|------|---|---|---|
| Generator | Generator | Green | ⚡ |
| BusBar | BusBar | Blue | ◼ |
| Load | Load | Orange | 🔌 |
| Transmission-Line | Transmission-Line | Purple | ≈ |
| Transformer | Transformer | Red | ⚙ |
| Wind-Generator | Wind-Generator | Cyan | 💨 |
| Solar-PV | Solar-PV | Yellow | ☀ |

## Key Interactions

### Adding Components
1. Tap menu button (☰) to open left drawer
2. Select a component type from the list
3. Component is added to the canvas at default position (200, 250)

### Positioning Components
1. Long press on a component
2. Drag to move to desired location
3. Release to drop

### Connecting Components
1. Select first component (tap once)
2. Component will highlight with green border
3. Tap on second component to create connection
4. Connection line appears between both components

### Zoom Controls
- **Zoom In**: Tap + button in top bar
- **Zoom Out**: Tap - button in top bar
- **Reset**: Tap ↻ button to reset zoom and pan

### View Component Properties
- Tap menu button (☱) on right to open properties panel
- Select a component on canvas to view its details

## State Management Architecture

### CircuitNotifier
Manages circuit data:
- Components list
- Connections list
- Component selection
- Add/delete/update operations

### ZoomPanNotifier
Manages canvas transformations:
- Zoom level (0.5x - 3.0x)
- Pan offset
- Zoom in/out/reset methods

### AppNotifier
Manages UI state:
- Drawer visibility
- Panel visibility
- Bottom sheet visibility
- Screen selection

## Canvas Rendering

The canvas uses Flutter's CustomPaint API to render:

1. **Grid Layer** (bottom)
   - Adaptive spacing based on zoom level
   - Dots and lines for visual reference

2. **Connection Layer** (middle)
   - Bezier curves connecting components
   - Dynamic line width based on zoom

3. **Component Layer** (top)
   - Colored rectangles with component type indicator
   - Selection highlight (blue border)
   - Connection indicator (green circle)

## Next Steps (Future Phases)

### Phase 2: Backend Integration
- [ ] FastAPI backend setup
- [ ] REST API endpoints
- [ ] Simulation service integration

### Phase 3: Advanced Features
- [ ] Component property editing
- [ ] Layout save/load functionality
- [ ] Simulation results display
- [ ] Fault analysis visualization

### Phase 4: Performance & Polish
- [ ] Performance optimization
- [ ] Cross-platform testing
- [ ] UI/UX refinement
- [ ] Accessibility improvements

## Dependencies

```yaml
flutter:
  sdk: flutter

# State Management
provider: ^6.4.0

# UI & Fonts
google_fonts: ^6.1.0

# HTTP (for future backend)
dio: ^5.3.0

# Utilities
uuid: ^4.0.0
```

## Development Notes

- All component positions are stored as `Offset2D` with x, y coordinates
- Canvas transforms (pan/zoom) are applied in the CustomPainter
- Gestures are handled in CircuitCanvas widget
- Component dragging uses long press + drag for better UX

## Troubleshooting

### Canvas not rendering
- Check that component positions are properly initialized
- Verify CustomPainter's componentPositions map is updated

### Zoom/Pan not working
- Ensure GestureDetector's onVerticalDragUpdate and pan methods are connected
- Check ZoomPanNotifier's state is properly notifying listeners

### Components not selectable
- Verify tap gesture coordinates are converted to world space
- Check component size calculations match rendering

## License

[Your License Here]

## Contact

For questions or issues, contact the development team.
