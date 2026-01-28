import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

/// Overlay para la cámara con guía de escaneo
class ScanOverlay extends StatelessWidget {
  const ScanOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScanOverlayPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    // Área de escaneo (rectángulo en el centro)
    const double horizontalPadding = 32;
    const double verticalPadding = 160;
    final scanRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        horizontalPadding,
        verticalPadding,
        size.width - horizontalPadding,
        size.height - verticalPadding,
      ),
      const Radius.circular(16),
    );

    // Dibujar el overlay oscuro con hueco
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(scanRect)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);

    // Dibujar borde del área de escaneo
    final borderPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(scanRect, borderPaint);

    // Dibujar esquinas destacadas
    _drawCorners(canvas, scanRect, AppColors.primary);
  }

  void _drawCorners(Canvas canvas, RRect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cornerLength = 30.0;
    const cornerOffset = 1.5;

    // Esquina superior izquierda
    canvas.drawLine(
      Offset(rect.left - cornerOffset, rect.top + cornerLength),
      Offset(rect.left - cornerOffset, rect.top - cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left - cornerOffset, rect.top - cornerOffset),
      Offset(rect.left + cornerLength, rect.top - cornerOffset),
      paint,
    );

    // Esquina superior derecha
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.top - cornerOffset),
      Offset(rect.right + cornerOffset, rect.top - cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right + cornerOffset, rect.top - cornerOffset),
      Offset(rect.right + cornerOffset, rect.top + cornerLength),
      paint,
    );

    // Esquina inferior izquierda
    canvas.drawLine(
      Offset(rect.left - cornerOffset, rect.bottom - cornerLength),
      Offset(rect.left - cornerOffset, rect.bottom + cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left - cornerOffset, rect.bottom + cornerOffset),
      Offset(rect.left + cornerLength, rect.bottom + cornerOffset),
      paint,
    );

    // Esquina inferior derecha
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.bottom + cornerOffset),
      Offset(rect.right + cornerOffset, rect.bottom + cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right + cornerOffset, rect.bottom + cornerOffset),
      Offset(rect.right + cornerOffset, rect.bottom - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
