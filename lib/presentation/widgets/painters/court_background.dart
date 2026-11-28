import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CourtBackgroundPainter extends CustomPainter {
  final bool drawVertical;
  CourtBackgroundPainter({required this.drawVertical});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.line.withOpacity(0.55)..style = PaintingStyle.stroke..strokeWidth = 2;
    if (drawVertical) {
      final x = size.width / 2;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 120, paint);
  }
  @override
  bool shouldRepaint(covariant CourtBackgroundPainter oldDelegate) => oldDelegate.drawVertical != drawVertical;
}