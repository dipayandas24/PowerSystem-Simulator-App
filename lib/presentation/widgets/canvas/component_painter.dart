import 'package:flutter/material.dart';
import '../../../domain/entities/power_component.dart';

class ComponentPainter extends CustomPainter {
  final List<PowerComponent> components;
  final int? selectedComponentId;
  final double zoomLevel;
  final Offset panOffset;

  ComponentPainter({
    required this.components,
    required this.selectedComponentId,
    required this.zoomLevel,
    required this.panOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw each component
    for (final component in components) {
      final adjustedPos = Offset(
        component.position.dx * zoomLevel + panOffset.dx,
        component.position.dy * zoomLevel + panOffset.dy,
      );

      // Draw component circle/box
      final paint = Paint()
        ..color = component.displayColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(adjustedPos, 20 * zoomLevel, paint);

      // Draw selection highlight if selected
      if (component.id == selectedComponentId) {
        final selectPaint = Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawCircle(adjustedPos, 22 * zoomLevel, selectPaint);
      }

      // Draw component label
      final textPainter = TextPainter(
        text: TextSpan(
          text: component.id.toString(),
          style: TextStyle(
            color: Colors.black,
            fontSize: 12 * zoomLevel,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          adjustedPos.dx - textPainter.width / 2,
          adjustedPos.dy - textPainter.height / 2,
        ),
      );

      // Draw type label below
      final typePainter = TextPainter(
        text: TextSpan(
          text: component.type.substring(0, (component.type.length / 2).ceil()),
          style: TextStyle(
            color: Colors.grey,
            fontSize: 8 * zoomLevel,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      typePainter.layout();
      typePainter.paint(
        canvas,
        Offset(
          adjustedPos.dx - typePainter.width / 2,
          adjustedPos.dy + 25 * zoomLevel,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(ComponentPainter oldDelegate) {
    return oldDelegate.components != components ||
        oldDelegate.selectedComponentId != selectedComponentId ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.panOffset != panOffset;
  }
}
