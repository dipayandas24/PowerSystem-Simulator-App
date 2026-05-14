import 'package:flutter/material.dart';
import '../models/component.dart';
import '../models/connection.dart';

class CircuitPainter extends CustomPainter {
  final List<Component> components;
  final List<Connection> connections;
  final double zoomLevel;
  final Offset panOffset;
  final double gridSpacing;
  final String? selectedComponentId;
  final String? connectionStartId;
  final Map<String, Offset> componentPositions;

  CircuitPainter({
    required this.components,
    required this.connections,
    required this.zoomLevel,
    required this.panOffset,
    this.gridSpacing = 25,
    this.selectedComponentId,
    this.connectionStartId,
    required this.componentPositions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Save canvas state
    canvas.save();

    // Apply pan and zoom transforms
    canvas.translate(panOffset.dx, panOffset.dy);

    // Draw grid
    _drawGrid(canvas, size);

    // Draw connections
    _drawConnections(canvas, size);

    // Draw components
    _drawComponents(canvas, size);

    // Restore canvas state
    canvas.restore();
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 1.0 / zoomLevel; // Adjust line width for zoom

    final spacing = (gridSpacing * zoomLevel).toInt();

    // Draw vertical lines
    for (double x = -500; x < size.width + 500; x += spacing) {
      canvas.drawLine(
        Offset(x, -500),
        Offset(x, size.height + 500),
        gridPaint,
      );
    }

    // Draw horizontal lines
    for (double y = -500; y < size.height + 500; y += spacing) {
      canvas.drawLine(
        Offset(-500, y),
        Offset(size.width + 500, y),
        gridPaint,
      );
    }

    // Draw grid dots
    final dotPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (double x = -500; x < size.width + 500; x += spacing) {
      for (double y = -500; y < size.height + 500; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, dotPaint);
      }
    }
  }

  void _drawConnections(Canvas canvas, Size size) {
    for (final connection in connections) {
      final startPos = componentPositions[connection.startComponentId];
      final endPos = componentPositions[connection.endComponentId];

      if (startPos != null && endPos != null) {
        final paint = Paint()
          ..color = Colors.black
          ..strokeWidth = connection.lineWidth * zoomLevel
          ..strokeCap = StrokeCap.round;

        // Draw connection line with bezier curve
        final path = Path();
        path.moveTo(startPos.dx, startPos.dy);

        // Simple bezier curve for visual appeal
        final controlX = (startPos.dx + endPos.dx) / 2;
        final controlY = (startPos.dy + endPos.dy) / 2 - 50;

        path.quadraticBezierTo(controlX, controlY, endPos.dx, endPos.dy);

        canvas.drawPath(path, paint);

        // Draw connection points
        canvas.drawCircle(
          startPos,
          4 * zoomLevel,
          paint..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          endPos,
          4 * zoomLevel,
          paint..style = PaintingStyle.fill,
        );
      }
    }
  }

  void _drawComponents(Canvas canvas, Size size) {
    for (final component in components) {
      final position = componentPositions[component.id];
      if (position != null) {
        _drawComponent(canvas, component, position);
      }
    }
  }

  void _drawComponent(Canvas canvas, Component component, Offset position) {
    final size = component.getSize();
    final width = size.width * zoomLevel;
    final height = size.height * zoomLevel;

    final rect = Rect.fromCenter(
      center: position,
      width: width,
      height: height,
    );

    // Draw component background
    final paint = Paint()
      ..color = component.type.color
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, 8 * zoomLevel),
      paint,
    );

    // Draw border if selected
    if (component.id == selectedComponentId) {
      final borderPaint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * zoomLevel;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, 8 * zoomLevel),
        borderPaint,
      );
    }

    // Draw connection indicator if this is the start of a connection
    if (component.id == connectionStartId) {
      final indicatorPaint = Paint()
        ..color = Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * zoomLevel;

      canvas.drawCircle(position, (width / 2 + 10) * zoomLevel, indicatorPaint);
    }

    // Draw component icon (simple colored box for now)
    final textPainter = TextPainter(
      text: TextSpan(
        text: component.type.displayName[0],
        style: TextStyle(
          color: Colors.white,
          fontSize: 14 * zoomLevel,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(CircuitPainter oldDelegate) {
    return oldDelegate.components != components ||
        oldDelegate.connections != connections ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.selectedComponentId != selectedComponentId ||
        oldDelegate.connectionStartId != connectionStartId ||
        oldDelegate.componentPositions != componentPositions;
  }
}
