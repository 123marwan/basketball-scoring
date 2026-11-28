import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/game_state.dart';
import '../../../domain/entities/player.dart';

class ResultDialogView extends StatelessWidget {
  final GameState state;
  final VoidCallback onNew;
  final VoidCallback? onNextQuarter;

  const ResultDialogView({
    super.key,
    required this.state,
    required this.onNew,
    this.onNextQuarter,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final totals = s.totals;
    final isTie = totals[0] == totals[1];
    final winnerIdx = totals[0] >= totals[1] ? 0 : 1;
    final winnerName = winnerIdx == 0 ? s.nameA : s.nameB;
    final winnerColor = winnerIdx == 0 ? AppColors.orange : AppColors.teal;
    final title = isTie ? AppStrings.tie : '${AppStrings.winner}: $winnerName';
    final maxH = MediaQuery.of(context).size.height * 0.85;

    return Dialog(
      backgroundColor: AppColors.panel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: isTie ? AppColors.mute : winnerColor, width: 3),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxWidth: 640, maxHeight: maxH),
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                AppStrings.matchSummary,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.mute, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: isTie ? AppColors.text : winnerColor),
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${totals[0]} - ${totals[1]}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: AppColors.text),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isTie
                    ? '${s.nameA} • ${s.nameB}'
                    : '${AppStrings.wonBy} ${(totals[winnerIdx] - totals[1 - winnerIdx]).abs()} ${AppStrings.pointsWord}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mute, fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.s16),
              _section(AppStrings.quarterBreakdown, _quarterBreakdown(s)),
              const SizedBox(height: AppSpacing.s12),
              _section(AppStrings.topScorers, _topScorers(s)),
              const SizedBox(height: AppSpacing.s12),
              _section(AppStrings.playerFouls, _foulsAndLineup(s)),
              const SizedBox(height: AppSpacing.s16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (onNextQuarter != null)
                    _btn(AppStrings.nextQuarter, filled: false, onTap: onNextQuarter!),
                  _btn(AppStrings.newMatch, filled: true, onTap: onNew),
                  _btn(AppStrings.close, filled: false, onTap: () => Navigator.of(context).pop()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, Widget child) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.panelAlt.withOpacity(0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      );

  Widget _quarterBreakdown(GameState s) {
    final headers = <String>[
      'الفريق',
      ...List.generate(s.periods.length, (i) => i < 4 ? 'Q${i + 1}' : (i == 4 ? 'OT' : 'OT${i - 3}')),
      AppStrings.total
    ];
    Widget row(String name, List<String> vals, Color c) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c, fontWeight: FontWeight.w700)),
              ),
              ...vals.map((v) => Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        v,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ),
                  )),
            ],
          ),
        );
    final aVals = [...s.periods.map((p) => '${p.a}'), '${s.totals[0]}'];
    final bVals = [...s.periods.map((p) => '${p.b}'), '${s.totals[1]}'];
    return Column(
      children: [
        row('', headers.sublist(1), AppColors.mute),
        const Divider(height: 12),
        row(s.nameA, aVals, AppColors.orange),
        row(s.nameB, bVals, AppColors.teal),
      ],
    );
  }

  Widget _topScorers(GameState s) {
    List<Player> all = [
      ...s.rosters[0].players.map((p) => p.copyWith(name: '${s.nameA} - ${p.name}')),
      ...s.rosters[1].players.map((p) => p.copyWith(name: '${s.nameB} - ${p.name}'))
    ];
    all.sort((a, b) => b.points.compareTo(a.points));
    final top = all.where((p) => p.points > 0).take(5).toList();
    if (top.isEmpty) return const Text('لا توجد نقاط مسجلة للاعبين', style: TextStyle(color: AppColors.mute));
    return Column(
      children: top
          .map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text('${p.points}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _foulsAndLineup(GameState s) {
    Widget teamBlock(String name, Color color, List<Player> players, List<String> activeIds) {
      final sorted = [...players]..sort((a, b) => b.fouls.compareTo(a.fouls));
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(AppStrings.activeLineup, style: TextStyle(fontSize: 12, color: AppColors.mute)),
            ...players.where((p) => activeIds.contains(p.id)).map((p) => Text('• ${p.name} (${p.fouls})', style: const TextStyle(fontSize: 12))),
            const SizedBox(height: 6),
            const Text(AppStrings.playerFouls, style: TextStyle(fontSize: 12, color: AppColors.mute)),
            ...sorted.take(5).map((p) => Text('${p.name}: ${p.fouls}', style: const TextStyle(fontSize: 12))),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        teamBlock(s.nameA, AppColors.orange, s.rosters[0].players, s.rosters[0].activeIds),
        const SizedBox(width: 12),
        teamBlock(s.nameB, AppColors.teal, s.rosters[1].players, s.rosters[1].activeIds),
      ],
    );
  }

  Widget _btn(String label, {required bool filled, required VoidCallback onTap}) => SizedBox(
        width: 135,
        child: Material(
          color: filled ? Colors.white : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: filled ? BorderSide.none : const BorderSide(color: AppColors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  color: filled ? AppColors.bg : AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
}