import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/constants.dart';

class CanvasGridPainter extends CustomPainter {
  final double zoomLevel;
  final Offset panOffset;

  CanvasGridPainter({
    required this.zoomLevel,
    required this.panOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw white background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = AppTheme.canvasWhite,
    );

    // Calculate grid spacing based on zoom
    int spacing = (AppConstants.originalGridSpacing * zoomLevel).toInt();
    if (spacing < AppConstants.minGridSpacing) {
      spacing = AppConstants.minGridSpacing;
    }

    final gridPaint = Paint()
      ..color = AppTheme.gridGrey
      ..style = PaintingStyle.fill;

    // Draw grid dots with pan offset applied
    for (double x = -spacing * 10; x < size.width + spacing * 10; x += spacing) {
      for (double y = -spacing * 10; y < size.height + spacing * 10; y += spacing) {
        final adjustedX = x + panOffset.dx;
        final adjustedY = y + panOffset.dy;

        canvas.drawCircle(
          Offset(adjustedX, adjustedY),
          1,
          gridPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(CanvasGridPainter oldDelegate) {
    return oldDelegate.zoomLevel != zoomLevel || oldDelegate.panOffset != panOffset;
  }
}
