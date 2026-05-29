import 'package:flutter/material.dart';
import '../../../domain/entities/connection.dart';
import '../../../domain/entities/power_component.dart';

class ConnectionPainter extends CustomPainter {
  final List<Connection> connections;
  final List<PowerComponent> components;
  final double zoomLevel;
  final Offset panOffset;

  ConnectionPainter({
    required this.connections,
    required this.components,
    required this.zoomLevel,
    required this.panOffset,
  });

  Offset? _getComponentPosition(int componentId) {
    try {
      final component = components.firstWhere((c) => c.id == componentId);
      return Offset(
        component.position.dx * zoomLevel + panOffset.dx,
        component.position.dy * zoomLevel + panOffset.dy,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw each connection
    for (final connection in connections) {
      final startPos = _getComponentPosition(connection.startComponentId);
      final endPos = _getComponentPosition(connection.endComponentId);

      if (startPos != null && endPos != null) {
        canvas.drawLine(startPos, endPos, paint);
      }
    }
  }

  @override
  bool shouldRepaint(ConnectionPainter oldDelegate) {
    return oldDelegate.connections != connections ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.panOffset != panOffset;
  }
}
