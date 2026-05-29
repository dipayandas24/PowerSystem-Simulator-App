import 'package:flutter/material.dart';
import '../../../domain/entities/power_component.dart';
import '../../../domain/entities/connection.dart';
import '../../../core/theme/app_theme.dart';

class CanvasPainter extends CustomPainter {
  final List<PowerComponent> components;
  final List<Connection> connections;
  final double zoomLevel;
  final Offset panOffset;
  final int? selectedComponentId;

  CanvasPainter({
    required this.components,
    required this.connections,
    required this.zoomLevel,
    required this.panOffset,
    this.selectedComponentId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw connection lines first (so they appear behind components)
    _drawConnections(canvas);

    // Draw components
    _drawComponents(canvas);
  }

  void _drawConnections(Canvas canvas) {
    for (final connection in connections) {
      final startComponent = components.firstWhere(
        (c) => c.id == connection.startComponentId,
        orElse: () => components.first,
      );
      final endComponent = components.firstWhere(
        (c) => c.id == connection.endComponentId,
        orElse: () => components.last,
      );

      final startPos = startComponent.position + panOffset;
      final endPos = endComponent.position + panOffset;

      final paint = Paint()
        ..color = Colors.black
        ..strokeWidth = 2 * zoomLevel
        ..style = PaintingStyle.stroke;

      canvas.drawLine(startPos, endPos, paint);
    }
  }

  void _drawComponents(Canvas canvas) {
    for (final component in components) {
      final position = component.position + panOffset;
      final size = 60 * zoomLevel;
      final halfSize = size / 2;

      // Draw component rectangle
      final rect = Rect.fromCenter(
        center: position,
        width: size,
        height: size,
      );

      final paint = Paint()
        ..color = component.displayColor
        ..style = PaintingStyle.fill;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(8 * zoomLevel)),
        paint,
      );

      // Draw border
      final borderPaint = Paint()
        ..color = selectedComponentId == component.id ? Colors.red : Colors.black
        ..strokeWidth = selectedComponentId == component.id ? 3 : 1
        ..style = PaintingStyle.stroke;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(8 * zoomLevel)),
        borderPaint,
      );

      // Draw text label below component
      final textPainter = TextPainter(
        text: TextSpan(
          text: component.displayName,
          style: TextStyle(
            color: Colors.black,
            fontSize: 9 * zoomLevel,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        position.translate(-textPainter.width / 2, halfSize + 5),
      );
    }
  }

  @override
  bool shouldRepaint(CanvasPainter oldDelegate) {
    return oldDelegate.components != components ||
        oldDelegate.connections != connections ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.selectedComponentId != selectedComponentId;
  }
}
