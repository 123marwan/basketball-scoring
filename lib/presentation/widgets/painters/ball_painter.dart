import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class BallPainter extends CustomPainter {
  final Color orange;
  BallPainter({required this.orange});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.46;
    canvas.drawCircle(center, r, Paint()..color = orange);
    final line = Paint()..color = AppColors.bg..style = PaintingStyle.stroke..strokeWidth = 3;
    canvas.drawLine(Offset(center.dx - r, center.dy), Offset(center.dx + r, center.dy), line);
    canvas.drawLine(Offset(center.dx, center.dy - r), Offset(center.dx, center.dy + r), line);
    final arc1 = Path()..moveTo(center.dx - r * 0.35, center.dy - r + 3)..quadraticBezierTo(center.dx - r * 0.75, center.dy, center.dx - r * 0.35, center.dy + r - 3);
    final arc2 = Path()..moveTo(center.dx + r * 0.35, center.dy - r + 3)..quadraticBezierTo(center.dx + r * 0.75, center.dy, center.dx + r * 0.35, center.dy + r - 3);
    canvas.drawPath(arc1, line); canvas.drawPath(arc2, line);
  }
  @override
  bool shouldRepaint(covariant BallPainter oldDelegate) => oldDelegate.orange != orange;
}