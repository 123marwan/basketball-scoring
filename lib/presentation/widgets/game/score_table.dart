import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/enums/game_status.dart';
import '../../controllers/game_controller.dart';

class ScoreTableWidget extends StatelessWidget {
  final GameController c;
  const ScoreTableWidget({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final s = c.state; final totals = s.totals; final finished = s.status == GameStatus.finished; final winner = finished ? s.result?.winnerIndex : null;
    final cols = <String>['team'];
    for (int i = 0; i < s.periods.length; i++) { cols.add(i < 4 ? 'Q${i + 1}' : (i == 4 ? 'OT' : 'OT${i - 3}')); }
    cols.add(AppStrings.total);

    TableRow headerRow() => TableRow(children: cols.map((col) {
      final isCurrent = _isCurrentCol(col);
      return _cell(text: col == 'team' ? '' : col, isHeader: true, highlight: isCurrent, align: col == 'team' ? TextAlign.right : TextAlign.center);
    }).toList());

    TableRow pointsRow(int team) {
      final color = team == 0 ? AppColors.orange : AppColors.teal; final name = team == 0 ? s.nameA : s.nameB; final isWinner = winner == team;
      return TableRow(decoration: BoxDecoration(color: isWinner ? color.withOpacity(0.08) : null), children: cols.map((col) {
        if (col == 'team') return _cell(text: name, color: color, bold: true, align: TextAlign.right);
        if (col == AppStrings.total) return _cell(text: '${totals[team]}', bold: true, fontSize: 18, highlight: _isCurrentCol(col), bgHighlight: isWinner ? color.withOpacity(0.12) : null);
        final idx = _colIndex(col); final val = idx != null && idx < s.periods.length ? (team == 0 ? s.periods[idx].a : s.periods[idx].b) : 0;
        return _cell(text: '$val', bold: true, highlight: _isCurrentCol(col));
      }).toList());
    }

    TableRow foulsRow(int team) {
      int foulTotal = 0; for (final p in s.periods) { foulTotal += team == 0 ? p.foulsA : p.foulsB; }
      return TableRow(children: cols.map((col) {
        if (col == 'team') return _cell(text: AppStrings.foulsRow, color: AppColors.mute, fontSize: 13, align: TextAlign.right);
        if (col == AppStrings.total) return _cell(text: '$foulTotal', color: AppColors.mute, fontSize: 13, highlight: _isCurrentCol(col));
        final idx = _colIndex(col); final val = idx != null && idx < s.periods.length ? (team == 0 ? s.periods[idx].foulsA : s.periods[idx].foulsB) : 0;
        return _cell(text: '$val', color: AppColors.mute, fontSize: 13, highlight: _isCurrentCol(col));
      }).toList());
    }

    final table = Table(defaultVerticalAlignment: TableCellVerticalAlignment.middle, columnWidths: {for (int i = 0; i < cols.length; i++) i: const IntrinsicColumnWidth()}, children: [headerRow(), pointsRow(0), foulsRow(0), pointsRow(1), foulsRow(1)]);
    return Container(decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)), padding: const EdgeInsets.all(AppSpacing.s12), child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: table));
  }

  int? _colIndex(String col) { if (col.startsWith('Q')) return int.tryParse(col.substring(1))! - 1; if (col == 'OT') return 4; if (col.startsWith('OT')) return 3 + int.parse(col.substring(2)); return null; }
  bool _isCurrentCol(String col) { if (c.state.status == GameStatus.finished) return false; if (col == 'team' || col == AppStrings.total) return false; return _colIndex(col) == c.state.current; }

  Widget _cell({required String text, Color? color, bool bold = false, bool isHeader = false, bool highlight = false, Color? bgHighlight, double? fontSize, TextAlign align = TextAlign.center}) {
    final bg = bgHighlight ?? (highlight ? Colors.white.withOpacity(0.06) : null);
    final isNumeric = RegExp(r'^-?\d+$').hasMatch(text);
    final isLtr = isNumeric || text == AppStrings.total || text.startsWith('Q') || text.startsWith('OT');
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), color: bg, child: text.isEmpty ? const SizedBox(width: 60) : Directionality(textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl, child: Text(text, textAlign: align, style: TextStyle(color: color ?? (isHeader ? AppColors.mute : AppColors.text), fontWeight: bold || isHeader ? FontWeight.w700 : FontWeight.w500, fontSize: fontSize ?? (isHeader ? 14 : 16), fontFeatures: const [FontFeature.tabularFigures()]))));
  }
}