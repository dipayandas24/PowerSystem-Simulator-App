import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/power_component.dart';
import '../../../domain/entities/connection.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/ui_state_provider.dart';
import '../dialogs/parameter_editor.dart';
import 'canvas_grid_painter.dart';
import 'connection_painter.dart';

class CanvasWidget extends ConsumerStatefulWidget {
  const CanvasWidget({Key? key}) : super(key: key);

  @override
  ConsumerState<CanvasWidget> createState() => _CanvasWidgetState();
}

class _CanvasWidgetState extends ConsumerState<CanvasWidget> {
  Offset _panStart = Offset.zero;
  PowerComponent? _draggingComponent;
  PowerComponent? _firstSelectedComponent;

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final uiState = ref.watch(uiStateProvider);

    return GestureDetector(
      onScaleStart: (details) {
        _panStart = details.focalPoint;
      },
      onScaleUpdate: (details) {
        // Handle pinch zoom with reduced sensitivity
        if (details.scale != 1.0) {
          final scaleDelta = (details.scale - 1.0) * 0.3; // Reduce sensitivity
          final newZoom = (appState.zoomLevel * (1.0 + scaleDelta))
              .clamp(AppConstants.minZoom, AppConstants.maxZoom);
          ref.read(appStateProvider.notifier).setZoomLevel(newZoom);
        }
        // Pan with increased sensitivity
        final delta = details.focalPoint - _panStart;
        _panStart = details.focalPoint;
        if (_draggingComponent == null) {
          ref.read(appStateProvider.notifier).setPanOffset(
            Offset(
              appState.panOffset.dx + (delta.dx * 1.5), // Increase pan sensitivity
              appState.panOffset.dy + (delta.dy * 1.5),
            ),
          );
        }
      },
      onScaleEnd: (_) {
        _draggingComponent = null;
      },
      child: Container(
        color: AppTheme.surfaceContainerLowest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Grid background
            CustomPaint(
              painter: CanvasGridPainter(
                zoomLevel: appState.zoomLevel,
                panOffset: appState.panOffset,
              ),
              size: Size.infinite,
            ),

            // Connections (lines)
            CustomPaint(
              painter: ConnectionPainter(
                connections: appState.connections,
                components: appState.components,
                zoomLevel: appState.zoomLevel,
                panOffset: appState.panOffset,
              ),
              size: Size.infinite,
            ),

            // Components as positioned image widgets so they can be individually dragged
            ...appState.components.map((component) {
              final adjustedPos = Offset(
                component.position.dx * appState.zoomLevel + appState.panOffset.dx,
                component.position.dy * appState.zoomLevel + appState.panOffset.dy,
              );

              final spriteSize = 120.0 * appState.zoomLevel;
              final labelHeight = spriteSize * 0.15;
              final totalHeight = spriteSize;

              return Positioned(
                left: adjustedPos.dx - spriteSize / 2,
                top: adjustedPos.dy - totalHeight / 2,
                width: spriteSize,
                height: totalHeight,
                child: GestureDetector(
                  onPanStart: (details) {
                    // Start dragging this component
                    setState(() {
                      _draggingComponent = component;
                    });
                    ref.read(uiStateProvider.notifier).selectComponent(component);
                  },
                  onPanUpdate: (details) {
                    if (_draggingComponent == null) return;

                    final delta = details.delta;
                    final newPosition = Offset(
                      _draggingComponent!.position.dx + (delta.dx / appState.zoomLevel),
                      _draggingComponent!.position.dy + (delta.dy / appState.zoomLevel),
                    );

                    final updated = _draggingComponent!.copyWith(position: newPosition);
                    ref.read(appStateProvider.notifier).updateComponent(updated);
                    _draggingComponent = updated;
                  },
                  onPanEnd: (details) {
                    _draggingComponent = null;
                  },
                  onTap: () {
                    // Connection logic on quick taps
                    if (_firstSelectedComponent == null) {
                      // First tap - select component
                      _firstSelectedComponent = component;
                      ref.read(uiStateProvider.notifier).selectComponent(component);
                      ref.read(uiStateProvider.notifier).updateStatus(
                        'Selected ${component.type} #${component.id} - tap another to connect',
                      );

                      // Auto-reset after 5 seconds
                      Future.delayed(const Duration(seconds: 5), () {
                        if (_firstSelectedComponent?.id == component.id) {
                          _firstSelectedComponent = null;
                          ref.read(uiStateProvider.notifier).deselectComponent();
                        }
                      });
                    } else if (_firstSelectedComponent!.id == component.id) {
                      // Tapped same component - deselect
                      _firstSelectedComponent = null;
                      ref.read(uiStateProvider.notifier).deselectComponent();
                      ref.read(uiStateProvider.notifier).updateStatus('Deselected');
                    } else {
                      // Second tap - create connection
                      ref.read(appStateProvider.notifier).addConnection(
                        Connection(
                          id: DateTime.now().millisecondsSinceEpoch,
                          startComponentId: _firstSelectedComponent!.id,
                          endComponentId: component.id,
                        ),
                      );
                      ref.read(uiStateProvider.notifier).updateStatus(
                        'Connected ${_firstSelectedComponent!.type} #${_firstSelectedComponent!.id} → ${component.type} #${component.id}',
                      );
                      _firstSelectedComponent = null;
                      ref.read(uiStateProvider.notifier).deselectComponent();
                    }
                  },
                  onLongPress: () {
                    // Open parameter editor dialog
                    showDialog(
                      context: context,
                      builder: (ctx) => ParameterEditor(
                        component: component,
                        onClose: () => Navigator.pop(ctx),
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Icon
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: spriteSize * 0.85,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: Image.asset(
                            _assetForType(component.type),
                            filterQuality: FilterQuality.high,
                          
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: _getColorForType(component.type),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  component.type[0],
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: spriteSize * 0.4,
                                  ),
                                ),
                              ),
                            );
                          },
                         ), 
                        ),
                      ),
                      // Label below icon
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: labelHeight,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            component.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: spriteSize * 0.09,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      // Selection border
                      if (uiState.selectedComponent?.id == component.id)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.blueAccent, width: 2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  String _assetForType(String type) {
    switch (type) {
      case 'Generator':
        return 'assets/icons/Generator.png';
      case 'BusBar':
        return 'assets/icons/BusBar.png';
      case 'Transmission-Line':
        return 'assets/icons/Transmission-Line.png';
      case 'Load':
        return 'assets/icons/Load.png';
      case 'Wind-Generator':
        return 'assets/icons/Wind-Generator.png';
      case 'Fault':
        return 'assets/icons/Fault.png';
      default:
        return 'assets/icons/AppLogo.png';
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'Generator':
        return Colors.deepOrange;
      case 'BusBar':
        return Colors.purple;
      case 'Transmission-Line':
        return Colors.teal;
      case 'Load':
        return Colors.blue;
      case 'Wind-Generator':
        return Colors.green;
      case 'Fault':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}