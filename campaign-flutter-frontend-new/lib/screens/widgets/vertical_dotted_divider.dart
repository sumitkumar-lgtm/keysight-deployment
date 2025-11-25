import 'package:flutter/material.dart';

class VerticalDottedDivider extends StatelessWidget {
  const VerticalDottedDivider({
    super.key,
    this.width = 1,
    this.color = Colors.grey,
    this.height = 100,
  });

  final double width;
  final Color color;
  final double height;

  @override
  Widget build(final BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _VerticalDottedLinePainter(color: color, width: width),
    );
  }
}

class _VerticalDottedLinePainter extends CustomPainter {
  _VerticalDottedLinePainter({required this.color, required this.width});

  final double width;
  final Color color;

  @override
  void paint(final Canvas canvas, final Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;

    final double dashHeight = 4;
    final double dashSpace = 4;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(0, startY),
        Offset(0, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(final CustomPainter oldDelegate) => false;
}
