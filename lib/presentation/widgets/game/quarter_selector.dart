import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/enums/game_status.dart';
import '../../controllers/game_controller.dart';

class QuarterSelector extends StatelessWidget {
  final GameController c;
  const QuarterSelector({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final s = c.state;
    final chips = <Widget>[];
    for (int i = 0; i < 4; i++) { chips.add(_chip(context, 'Q${i + 1}', i, dashed: false)); }
    for (int i = 4; i < s.periods.length; i++) {
      final ot = i - 3;
      chips.add(_chip(context, ot == 1 ? 'OT' : 'OT$ot', i, dashed: true));
    }
    return Semantics(
      label: 'الفترة الحالية ${s.periodLabel}',
      child: Center(child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: chips)),
    );
  }

  Widget _chip(BuildContext context, String label, int index, {required bool dashed}) {
    final s = c.state;
    final finishedGame = s.status == GameStatus.finished;
    final isCurrent = index == s.current && !finishedGame;
    final isPast = index < s.current || (finishedGame && index <= s.current);
    Color bg = Colors.transparent; Color text = AppColors.mute; BorderSide? side;
    if (isCurrent) { bg = const Color(0xFFEEF1FA); text = AppColors.bg; }
    else if (isPast) { text = AppColors.mute; side = const BorderSide(color: AppColors.line); }
    else { text = AppColors.mute.withOpacity(0.4); side = BorderSide(color: AppColors.line.withOpacity(0.4)); }
    final inner = Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Text(label, style: TextStyle(color: text, fontWeight: FontWeight.w700)));
    final tappable = InkWell(borderRadius: BorderRadius.circular(999), onTap: () => c.selectPeriod(index), child: inner);
    if (!dashed) {
      return Material(color: Colors.transparent, child: Ink(decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999), border: side == null ? null : Border.fromBorderSide(side)), child: tappable));
    }
    return Material(color: Colors.transparent, child: CustomPaint(painter: _DashedRRectPainter(color: isCurrent ? const Color(0xFFEEF1FA) : (isPast ? AppColors.line : AppColors.line.withOpacity(0.4)), fill: isCurrent ? const Color(0xFFEEF1FA) : null), child: tappable));
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color; final Color? fill;
  _DashedRRectPainter({required this.color, this.fill});
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(999));
    if (fill != null) canvas.drawRRect(rrect, Paint()..color = fill!);
    final path = Path()..addRRect(rrect);
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5;
    const dashWidth = 5.0, dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next.clamp(0, metric.length)), paint);
        distance = next + dashSpace;
      }
    }
  }
  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) => old.color != color || old.fill != fill;
}