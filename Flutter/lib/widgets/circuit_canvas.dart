import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/component.dart';
import '../providers/zoom_pan_provider.dart';
import '../providers/circuit_provider.dart';
import 'circuit_painter.dart';

class CircuitCanvas extends StatefulWidget {
  const CircuitCanvas({Key? key}) : super(key: key);

  @override
  State<CircuitCanvas> createState() => _CircuitCanvasState();
}

class _CircuitCanvasState extends State<CircuitCanvas> {
  final Map<String, Offset> _componentPositions = {};
  String? _draggingComponentId;
  Offset? _lastDragPosition;

  @override
  void initState() {
    super.initState();
    // Initialize component positions from circuit data
    _updateComponentPositions();
  }

  void _updateComponentPositions() {
    final circuitNotifier =
        Provider.of<CircuitNotifier>(context, listen: false);
    for (final component in circuitNotifier.components) {
      _componentPositions[component.id] =
          Offset(component.position.x, component.position.y);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateComponentPositions();
  }

  void _handleCanvasHitTest(Offset localPosition) {
    final circuitNotifier =
        Provider.of<CircuitNotifier>(context, listen: false);
    final zoomPan = Provider.of<ZoomPanNotifier>(context, listen: false);

    // Convert canvas position to world position
    final worldPosition =
        (localPosition - zoomPan.panOffset) / zoomPan.zoomLevel;

    // Check if click hits any component
    for (final component in circuitNotifier.components) {
      final pos = _componentPositions[component.id];
      if (pos != null) {
        final size = component.getSize();
        final rect = Rect.fromCenter(
          center: pos,
          width: size.width,
          height: size.height,
        );

        if (rect.contains(worldPosition)) {
          if (zoomPan.state.panOffset == Offset.zero) {
            // Normal click - select component
            circuitNotifier.selectComponent(component.id);
          }
          break;
        }
      }
    }
  }

  void _handleDragStart(DragStartDetails details) {
    final circuitNotifier =
        Provider.of<CircuitNotifier>(context, listen: false);
    final zoomPan = Provider.of<ZoomPanNotifier>(context, listen: false);

    final worldPosition =
        (details.localPosition - zoomPan.panOffset) / zoomPan.zoomLevel;

    for (final component in circuitNotifier.components) {
      final pos = _componentPositions[component.id];
      if (pos != null) {
        final size = component.getSize();
        final rect = Rect.fromCenter(
          center: pos,
          width: size.width,
          height: size.height,
        );

        if (rect.contains(worldPosition)) {
          setState(() {
            _draggingComponentId = component.id;
            _lastDragPosition = worldPosition;
          });
          break;
        }
      }
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_draggingComponentId != null && _lastDragPosition != null) {
      final circuitNotifier =
          Provider.of<CircuitNotifier>(context, listen: false);
      final zoomPan = Provider.of<ZoomPanNotifier>(context, listen: false);

      final worldPosition =
          (details.localPosition - zoomPan.panOffset) / zoomPan.zoomLevel;
      final delta = worldPosition - _lastDragPosition!;

      final component =
          circuitNotifier.getComponent(_draggingComponentId!)!;
      final newPosition = Offset2D(
        x: component.position.x + delta.dx,
        y: component.position.y + delta.dy,
      );

      circuitNotifier.updateComponent(
        component.copyWith(position: newPosition),
      );

      setState(() {
        _componentPositions[_draggingComponentId!] =
            Offset(newPosition.x, newPosition.y);
        _lastDragPosition = worldPosition;
      });
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    setState(() {
      _draggingComponentId = null;
      _lastDragPosition = null;
    });
  }

  void _handlePanStart(DragStartDetails details) {
    // Pan start - only if not on a component
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final zoomPan = Provider.of<ZoomPanNotifier>(context, listen: false);
    zoomPan.pan(details.delta);
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Consumer3<CircuitNotifier, ZoomPanNotifier, CircuitNotifier>(
        builder: (context, circuitNotifier, zoomPanNotifier, _, __) {
          _updateComponentPositions();

          return GestureDetector(
            onTapUp: (details) => _handleCanvasHitTest(details.localPosition),
            onVerticalDragStart: _handlePanStart,
            onVerticalDragUpdate: _handlePanUpdate,
            onHorizontalDragStart: _handlePanStart,
            onHorizontalDragUpdate: _handlePanUpdate,
            onLongPressMoveUpdate: (details) {
              // For dragging components
              _handleDragStart(
                DragStartDetails(
                  globalPosition: details.globalPosition,
                  localPosition: details.localPosition,
                ),
              );
              _handleDragUpdate(
                DragUpdateDetails(
                  globalPosition: details.globalPosition,
                  localPosition: details.localPosition,
                  delta: details.delta,
                ),
              );
            },
            child: CustomPaint(
              painter: CircuitPainter(
                components: circuitNotifier.components,
                connections: circuitNotifier.connections,
                zoomLevel: zoomPanNotifier.zoomLevel,
                panOffset: zoomPanNotifier.panOffset,
                selectedComponentId: circuitNotifier.selectedComponentId,
                connectionStartId: circuitNotifier.connectionStartId,
                componentPositions: _componentPositions,
              ),
              size: Size.infinite,
            ),
          );
        },
      ),
    );
  }
}
