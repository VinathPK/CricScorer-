import 'package:flutter/material.dart';

class TrapezoidPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final double slantAmount;
  final double borderWidth;

  const TrapezoidPainter({
    required this.fillColor,
    required this.borderColor,
    required this.slantAmount,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final topLeft = Offset(0, 0);
    final topRight = Offset(size.width, 0);
    final bottomRight = Offset(size.width - slantAmount, size.height);
    final bottomLeft = Offset(slantAmount, size.height);

    final path = Path()
      ..moveTo(topLeft.dx, topLeft.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..close();

    canvas.drawShadow(path, Colors.black, 4.0, false);
    canvas.drawPath(path, Paint()..color = fillColor);

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    canvas.drawLine(topLeft, topRight, borderPaint);
    canvas.drawLine(bottomLeft, bottomRight, borderPaint);
    canvas.drawLine(topLeft, bottomLeft, borderPaint);
    canvas.drawLine(topRight, bottomRight, borderPaint);
  }

  @override
  bool shouldRepaint(TrapezoidPainter old) =>
      old.fillColor != fillColor ||
          old.borderColor != borderColor ||
          old.slantAmount != slantAmount ||
          old.borderWidth != borderWidth;
}