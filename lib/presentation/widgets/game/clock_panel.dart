import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/enums/game_status.dart';
import '../../controllers/game_controller.dart';

class ClockPanel extends StatefulWidget {
  final GameController c;
  const ClockPanel({super.key, required this.c});
  @override
  State<ClockPanel> createState() => _ClockPanelState();
}

class _ClockPanelState extends State<ClockPanel> with TickerProviderStateMixin {
  late final AnimationController _blink;
  late final AnimationController _shotPulse;
  bool _wasTimeUp = false;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _shotPulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  }

  @override
  void didUpdateWidget(covariant ClockPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isTimeUp = widget.c.state.status == GameStatus.timeUp;
    if (isTimeUp && !_wasTimeUp && !MediaQuery.of(context).disableAnimations) {
      _blink.forward(from: 0);
      _blink.repeat(reverse: true);
      Future.delayed(const Duration(milliseconds: 1000), () { if (mounted) { _blink.stop(); _blink.value = 1.0; } });
    }
    _wasTimeUp = isTimeUp;

    final shotSec = (widget.c.state.shotClockMs / 1000).ceil();
    final shouldPulse = shotSec <= 5 && widget.c.state.status == GameStatus.running;
    if (shouldPulse && !_shotPulse.isAnimating && !MediaQuery.of(context).disableAnimations) {
      _shotPulse.repeat(reverse: true);
    } else if (!shouldPulse && _shotPulse.isAnimating) {
      _shotPulse.stop();
      _shotPulse.value = 1.0;
    }
  }

  @override
  void dispose() { _blink.dispose(); _shotPulse.dispose(); super.dispose(); }

  String _fmt(int ms) {
    final totalSec = (ms / 1000).ceil();
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _confirmEnd(BuildContext context) async {
    final c = widget.c;
    if (c.state.isFinal) {
      final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.endMatchConfirmTitle),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(AppStrings.confirm))],
      ));
      if (ok == true) c.endPeriod();
    } else { c.endPeriod(); }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c; final s = c.state; final compact = MediaQuery.of(context).size.width < 720;
    final isTimeUp = s.status == GameStatus.timeUp;
    String mainLabel; bool mainEnabled = true;
    switch (s.status) {
      case GameStatus.ready: mainLabel = AppStrings.start; break;
      case GameStatus.running: mainLabel = AppStrings.pause; break;
      case GameStatus.paused: mainLabel = AppStrings.resume; break;
      case GameStatus.timeUp: case GameStatus.finished: mainLabel = AppStrings.timeEnded; mainEnabled = false; break;
    }
    final endLabel = s.isFinal ? AppStrings.endMatch : AppStrings.endPeriod;
    final shotSec = (s.shotClockMs / 1000).ceil();
    final shotWarn = shotSec <= 5;

    final clock = AnimatedBuilder(animation: _blink, builder: (context, _) {
      final op = (isTimeUp && _blink.isAnimating) ? (0.3 + 0.7 * _blink.value) : 1.0;
      return Opacity(opacity: op, child: Directionality(textDirection: TextDirection.ltr, child: Text(_fmt(s.remainingMs), style: TextStyle(fontSize: compact ? 48 : 54, fontWeight: FontWeight.w900, color: isTimeUp ? AppColors.danger : AppColors.text, fontFeatures: const [FontFeature.tabularFigures()]))));
    });

    final shotClock = AnimatedBuilder(animation: _shotPulse, builder: (context, _) {
      final pulse = _shotPulse.isAnimating ? (0.75 + 0.25 * _shotPulse.value) : 1.0;
      final color = shotWarn ? AppColors.danger : AppColors.teal;
      return Opacity(opacity: pulse, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.7))),
        child: Column(children: [
          const Text(AppStrings.shotClock, style: TextStyle(fontSize: 11, color: AppColors.mute, fontWeight: FontWeight.w700)),
          Directionality(textDirection: TextDirection.ltr, child: Text('$shotSec', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: color, fontFeatures: const [FontFeature.tabularFigures()]))),
          Row(mainAxisSize: MainAxisSize.min, children: [_miniBtn(AppStrings.reset24, () => c.resetShotClock(24000), isPrimary: true), const SizedBox(width: 6), _miniBtn(AppStrings.reset14, () => c.resetShotClock(14000))]),
        ]),
      ));
    });

    Widget mainBtn = _actionBtn(mainLabel, filled: true, enabled: mainEnabled && s.status != GameStatus.finished, onTap: c.toggleClock);
    Widget endBtn = _actionBtn(endLabel, filled: false, enabled: s.status != GameStatus.finished, onTap: () => _confirmEnd(context));
    final label = Text(s.periodLabel, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: s.isOvertime ? AppColors.orange : AppColors.text));

    final body = compact
        ? Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 12, children: [label, clock, shotClock, Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [mainBtn, endBtn])])
        : Column(mainAxisSize: MainAxisSize.min, children: [label, const SizedBox(height: 8), clock, const SizedBox(height: 10), shotClock, const SizedBox(height: 12), SizedBox(width: double.infinity, child: mainBtn), const SizedBox(height: 8), SizedBox(width: double.infinity, child: endBtn)]);

    return Container(
      width: compact ? double.infinity : 220,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
      child: body,
    );
  }

  Widget _miniBtn(String text, VoidCallback onTap, {bool isPrimary = true}) => Material(
    color: isPrimary ? AppColors.teal.withOpacity(0.18) : Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isPrimary ? AppColors.teal : AppColors.line)),
    child: InkWell(borderRadius: BorderRadius.circular(8), onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isPrimary ? AppColors.teal : AppColors.text)))),
  );
  Widget _actionBtn(String label, {required bool filled, required bool enabled, required VoidCallback onTap}) => Semantics(label: label, button: true, child: Material(color: filled ? Colors.white : Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: filled ? BorderSide.none : const BorderSide(color: AppColors.text)), child: InkWell(borderRadius: BorderRadius.circular(12), onTap: enabled ? onTap : null, child: Container(height: 48, constraints: const BoxConstraints(minWidth: 56), padding: const EdgeInsets.symmetric(horizontal: 20), alignment: Alignment.center, child: Text(label, style: TextStyle(color: filled ? AppColors.bg : AppColors.text, fontWeight: FontWeight.w700, fontSize: 18))))));
}
