
import 'package:flutter/material.dart';

class ScanFramePainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double cornerRadius;
  final double strokeWidth;

  const ScanFramePainter({
    required this.color,
    this.cornerLength = 28,
    this.cornerRadius = 8,
    this.strokeWidth = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double length = cornerLength;
    final double radius = cornerRadius;

    final path = Path();

    // Top left
    path.moveTo(0, length);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(length, 0);

    // Top right
    path.moveTo(size.width - length, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(
      size.width,
      0,
      size.width,
      radius,
    );
    path.lineTo(size.width, length);

    // Bottom left
    path.moveTo(0, size.height - length);
    path.lineTo(0, size.height - radius);
    path.quadraticBezierTo(
      0,
      size.height,
      radius,
      size.height,
    );
    path.lineTo(length, size.height);

    // Bottom right
    path.moveTo(size.width - length, size.height);
    path.lineTo(size.width - radius, size.height);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width,
      size.height - radius,
    );
    path.lineTo(size.width, size.height - length);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ScanFramePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cornerLength != cornerLength ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
