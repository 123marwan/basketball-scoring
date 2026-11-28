import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class HoopPainter extends CustomPainter {
  final double ballProgress;
  final Color orange;
  HoopPainter({required this.ballProgress, required this.orange});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    canvas.save();
    canvas.scale(scale);
    final boardRect = RRect.fromRectAndRadius(const Rect.fromLTWH(45, 6, 110, 72), const Radius.circular(7));
    canvas.drawRRect(boardRect, Paint()..color = AppColors.panelAlt);
    canvas.drawRRect(boardRect, Paint()..color = AppColors.text..style = PaintingStyle.stroke..strokeWidth = 3);
    final inner = RRect.fromRectAndRadius(const Rect.fromLTWH(78, 36, 44, 32), Radius.zero);
    canvas.drawRRect(inner, Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 3);
    final ballCenter = Offset(100, 112 - 70 * (1 - ballProgress));
    const ballRadius = 27.0;
    canvas.drawCircle(ballCenter, ballRadius, Paint()..color = orange.withOpacity(ballProgress.clamp(0.0, 1.0)));
    final linePaint = Paint()..color = AppColors.bg..style = PaintingStyle.stroke..strokeWidth = 2;
    final cx = ballCenter.dx; final cy = ballCenter.dy;
    canvas.drawLine(Offset(cx - ballRadius, cy), Offset(cx + ballRadius, cy), linePaint);
    canvas.drawLine(Offset(cx, cy - ballRadius), Offset(cx, cy + ballRadius), linePaint);
    final arc1 = Path()..moveTo(cx - 9, cy - ballRadius + 2)..quadraticBezierTo(cx - 20, cy, cx - 9, cy + ballRadius - 2);
    final arc2 = Path()..moveTo(cx + 9, cy - ballRadius + 2)..quadraticBezierTo(cx + 20, cy, cx + 9, cy + ballRadius - 2);
    canvas.drawPath(arc1, linePaint); canvas.drawPath(arc2, linePaint);
    final netPaint = Paint()..color = Colors.white.withOpacity(0.75)..style = PaintingStyle.stroke..strokeWidth = 1.6;
    canvas.drawLine(const Offset(68, 88), const Offset(86, 124), netPaint);
    canvas.drawLine(const Offset(85, 92), const Offset(95, 128), netPaint);
    canvas.drawLine(const Offset(100, 93), const Offset(100, 130), netPaint);
    canvas.drawLine(const Offset(115, 92), const Offset(105, 128), netPaint);
    canvas.drawLine(const Offset(132, 88), const Offset(114, 124), netPaint);
    Path curve(double y, double inset) => Path()..moveTo(68 + inset, y)..quadraticBezierTo(100, y + 6, 132 - inset, y);
    canvas.drawPath(curve(100, 0), netPaint); canvas.drawPath(curve(112, 5), netPaint); canvas.drawPath(curve(124, 10), netPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 88), width: 68, height: 14), Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 5);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant HoopPainter oldDelegate) => oldDelegate.ballProgress != ballProgress || oldDelegate.orange != orange;
}