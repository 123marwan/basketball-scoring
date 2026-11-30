import 'dart:ui' show FontFeature;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/game_config.dart';
import '../../../domain/entities/player.dart';
import '../../../domain/enums/game_status.dart';
import '../../controllers/game_controller.dart';

class TeamCard extends StatefulWidget {
  final int team;
  final Color color;
  final GameController c;
  const TeamCard({super.key, required this.team, required this.color, required this.c});
  @override
  State<TeamCard> createState() => _TeamCardState();
}

class _TeamCardState extends State<TeamCard> {
  late final TextEditingController _nameCtrl;
  final FocusNode _focus = FocusNode();
  @override
  void initState() { super.initState(); final s = widget.c.state; _nameCtrl = TextEditingController(text: widget.team == 0 ? s.nameA : s.nameB); }
  @override
  void didUpdateWidget(covariant TeamCard oldWidget) { super.didUpdateWidget(oldWidget); final s = widget.c.state; final name = widget.team == 0 ? s.nameA : s.nameB; if (!_focus.hasFocus && _nameCtrl.text != name) _nameCtrl.text = name; }
  @override
  void dispose() { _nameCtrl.dispose(); _focus.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = widget.c; final s = c.state; final team = widget.team; final color = widget.color;
    final finished = s.status == GameStatus.finished;
    final score = s.totals[team];
    final fouls = s.teamFouls(team);
    final bonus = s.isBonus(team);
    final name = team == 0 ? s.nameA : s.nameB;

    return Opacity(opacity: finished ? 0.45 : 1.0, child: Container(
      decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(height: 5, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(22)))),
        Padding(padding: const EdgeInsets.all(AppSpacing.s16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _nameCtrl, focusNode: _focus, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700), decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 4)), onChanged: (v) => c.rename(team, v)),
          _dash(),
          const SizedBox(height: 8),
          if (s.config.scoreInputMode == ScoreInputMode.buttons)
            _ScoreButtons(score: score, color: color, enabled: !finished, onAdd: (n) => c.addPoints(team, n), onSet: (v) => c.setScore(team, v))
          else
            _ScoreWheel(score: score, color: color, enabled: !finished, onChanged: (v) => c.setScore(team, v)),
          const SizedBox(height: 8),
          _dash(),
          const SizedBox(height: AppSpacing.s12),
          _FoulCounter(c: c, team: team, fouls: fouls, bonus: bonus, name: name, enabled: !finished),
          const SizedBox(height: AppSpacing.s12),
          _dash(),
          const SizedBox(height: AppSpacing.s12),
          _TimeoutDots(c: c, team: team, color: color, name: name, enabled: !finished),
          const SizedBox(height: AppSpacing.s12),
          _dash(),
          const SizedBox(height: AppSpacing.s12),
          _RosterPanel(c: c, team: team, color: color, enabled: !finished),
        ])),
      ]),
    ));
  }

  Widget _dash() => CustomPaint(size: const Size(double.infinity, 1), painter: _DashedLinePainter(color: AppColors.line));
}

class _ScoreWheel extends StatefulWidget {
  final int score; final Color color; final bool enabled; final ValueChanged<int> onChanged;
  const _ScoreWheel({required this.score, required this.color, required this.enabled, required this.onChanged});
  @override
  State<_ScoreWheel> createState() => _ScoreWheelState();
}

class _ScoreWheelState extends State<_ScoreWheel> {
  double _acc = 0;
  void _handleDelta(double dy) {
    if (!widget.enabled) return;
    _acc += dy;
    const threshold = 18.0;
    while (_acc <= -threshold) { _acc += threshold; widget.onChanged(widget.score + 1); }
    while (_acc >= threshold) { _acc -= threshold; widget.onChanged((widget.score - 1).clamp(0, 999)); }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return LayoutBuilder(
      builder: (context, cons) {
        final cardWidth = cons.maxWidth;
        final size = (cardWidth * 0.42).clamp(48.0, 110.0);
        return Column(children: [
          Listener(
            onPointerSignal: (event) {
              if (event is PointerScrollEvent && widget.enabled) {
                if (event.scrollDelta.dy < 0) widget.onChanged(widget.score + 1);
                if (event.scrollDelta.dy > 0) widget.onChanged((widget.score - 1).clamp(0, 999));
              }
            },
            child: GestureDetector(
              onVerticalDragUpdate: (d) => _handleDelta(d.delta.dy),
              child: Container(
                height: size + 18,
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.panelAlt.withOpacity(0.35), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(top: 4, child: Icon(Icons.keyboard_arrow_up, color: AppColors.mute.withOpacity(0.8), size: 18)),
                  Positioned(bottom: 4, child: Icon(Icons.keyboard_arrow_down, color: AppColors.mute.withOpacity(0.8), size: 18)),
                  FittedBox(fit: BoxFit.scaleDown, child: Directionality(textDirection: TextDirection.ltr, child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) => ScaleTransition(scale: Tween<double>(begin: 0.9, end: 1).animate(anim), child: FadeTransition(opacity: anim, child: child)),
                    child: Text('${widget.score}', key: ValueKey(widget.score), style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: widget.color, fontFeatures: const [FontFeature.tabularFigures()])),
                  ))),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text('اسحب لأعلى/لأسفل لتعديل النتيجة', style: TextStyle(fontSize: 11, color: AppColors.mute)),
        ]);
      },
    );
  }
}

class _ScoreButtons extends StatelessWidget {
  final int score;
  final Color color;
  final bool enabled;
  final void Function(int delta) onAdd;
  final void Function(int value) onSet;
  const _ScoreButtons({required this.score, required this.color, required this.enabled, required this.onAdd, required this.onSet});

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final w = MediaQuery.of(context).size.width;
    final size = (w * 0.18).clamp(72.0, 120.0);
    Widget btn(String label, int delta, {bool filled = true}) {
      final bg = filled ? color : Colors.transparent;
      final fg = filled ? AppColors.bg : AppColors.text;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: enabled ? () { if (delta < 0) { onSet((score + delta).clamp(0, 999)); } else { onAdd(delta); } } : null,
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: filled ? null : Border.all(color: AppColors.line)),
                child: Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: fg)),
              ),
            ),
          ),
        ),
      );
    }
    return Column(children: [
      Container(
        height: size + 18,
        width: double.infinity,
        decoration: BoxDecoration(color: AppColors.panelAlt.withOpacity(0.35), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
        child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Directionality(textDirection: TextDirection.ltr, child: AnimatedSwitcher(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
          transitionBuilder: (child, anim) => ScaleTransition(scale: Tween<double>(begin: 0.9, end: 1).animate(anim), child: FadeTransition(opacity: anim, child: child)),
          child: Text('$score', key: ValueKey(score), style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: color, fontFeatures: const [FontFeature.tabularFigures()])),
        )))),
      ),
      const SizedBox(height: 10),
      Row(children: [btn('+1', 1), btn('+2', 2), btn('+3', 3)]),
      const SizedBox(height: 8),
      Row(children: [btn('-1', -1, filled: false), btn('-2', -2, filled: false), btn('-3', -3, filled: false)]),
    ]);
  }
}

class _FoulCounter extends StatelessWidget {
  final GameController c; final int team; final int fouls; final bool bonus; final String name; final bool enabled;
  const _FoulCounter({required this.c, required this.team, required this.fouls, required this.bonus, required this.name, required this.enabled});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      final tight = cons.maxWidth < 260;
      final label = Row(mainAxisSize: MainAxisSize.min, children: [
        const Flexible(child: Text(AppStrings.periodFouls, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: AppColors.mute))),
        if (bonus) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(12)), child: const Text(AppStrings.bonus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)))],
      ]);
      final counter = FittedBox(fit: BoxFit.scaleDown, child: Directionality(textDirection: TextDirection.ltr, child: Text('$fouls', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: bonus ? AppColors.danger : AppColors.text, fontFeatures: const [FontFeature.tabularFigures()]))));
      if (tight) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, const SizedBox(height: 8), Align(alignment: AlignmentDirectional.centerStart, child: counter)]);
      return Row(children: [Expanded(child: label), const SizedBox(width: 8), counter]);
    });
  }
}

class _TimeoutDots extends StatelessWidget {
  final GameController c; final int team; final Color color; final String name; final bool enabled;
  const _TimeoutDots({required this.c, required this.team, required this.color, required this.name, required this.enabled});
  @override
  Widget build(BuildContext context) {
    final s = c.state; final usedList = s.timeoutsUsed[team]; final available = usedList.where((u) => !u).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Flexible(child: Text(AppStrings.timeoutsLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: AppColors.mute))), const SizedBox(width: 8), Text('$available/${usedList.length}', style: const TextStyle(fontSize: 13, color: AppColors.text, fontWeight: FontWeight.w700))]),
      const SizedBox(height: 6),
      Wrap(spacing: 0, runSpacing: 4, children: List.generate(usedList.length, (i) {
        final used = usedList[i];
        return Semantics(label: '${AppStrings.timeoutWord} ${i + 1} $name ${used ? AppStrings.timeoutsUsed : AppStrings.timeoutsAvailable}', button: true, child: InkWell(onTap: enabled ? () => c.toggleTimeout(team, i) : null, borderRadius: BorderRadius.circular(22), child: SizedBox(width: 44, height: 44, child: Center(child: AnimatedContainer(duration: const Duration(milliseconds: 150), width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: used ? Colors.transparent : color, border: Border.all(color: used ? AppColors.mute : color, width: 2)), child: used ? const Icon(Icons.close, size: 12, color: AppColors.mute) : null)))));
      })),
    ]);
  }
}

class _RosterPanel extends StatelessWidget {
  final GameController c; final int team; final Color color; final bool enabled;
  const _RosterPanel({required this.c, required this.team, required this.color, required this.enabled});

  void _foulOptions(BuildContext context, Player p) {
    if (!enabled) return;
    final fouledOut = p.fouls >= 5;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${AppStrings.commitFoul}: ${p.name} (${p.fouls})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              if (fouledOut) ...[
                const SizedBox(height: 8),
                const Text(AppStrings.fouledOut, style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!fouledOut)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () { Navigator.pop(ctx); _commitFoul(context, p); },
                      icon: const Icon(Icons.add),
                      label: const Text('+1', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  if (p.fouls > 0)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.panelAlt, foregroundColor: AppColors.text, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () { Navigator.pop(ctx); _removeFoul(context, p); },
                      icon: const Icon(Icons.remove),
                      label: const Text('-1', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _commitFoul(BuildContext context, Player p) {
    if (!enabled || p.fouls >= 5) return;
    c.commitPlayerFoul(team, p.id);
    final newFouls = p.fouls + 1;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppStrings.commitFoul} - ${p.name} ($newFouls)'), duration: const Duration(seconds: 2)));
    if (newFouls >= 5) {
      Future.delayed(const Duration(milliseconds: 300), () { if (context.mounted) _sub(context, p.id, force: true); });
    }
  }

  void _removeFoul(BuildContext context, Player p) {
    if (!enabled || p.fouls <= 0) return;
    c.commitPlayerFoul(team, p.id, delta: -1);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppStrings.foulWord} - ${p.name} (${p.fouls - 1})'), duration: const Duration(seconds: 2)));
  }
  void _addPlayerPoints(BuildContext context, Player p) {
    if (!enabled) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${AppStrings.pointWord}: ${p.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
                children: [
                  ...[1, 2, 3].map((pts) => ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: AppColors.bg, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () { Navigator.pop(ctx); c.addPoints(team, pts, playerId: p.id); },
                    child: Text('+$pts', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  )),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.panelAlt, foregroundColor: AppColors.text, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: p.points > 0 ? () { Navigator.pop(ctx); c.addPoints(team, -1, playerId: p.id); } : null,
                    child: const Text('-1', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roster = c.state.rosters[team];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text(AppStrings.onCourt, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text))),
        Text('${roster.activeIds.length}/5', style: const TextStyle(fontSize: 12, color: AppColors.mute)),
      ]),
      const SizedBox(height: 8),
      ...roster.activePlayers.map((p) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: p.fouls >= 5 ? AppColors.danger.withOpacity(0.10) : AppColors.panelAlt.withOpacity(0.45), borderRadius: BorderRadius.circular(10), border: Border.all(color: p.fouls >= 5 ? AppColors.danger : AppColors.line)),
        child: LayoutBuilder(
          builder: (context, cons) {
            final isNarrow = cons.maxWidth < 240;
            final fouledOut = p.fouls >= 5;
            final playerNameWidget = InkWell(
              onTap: enabled ? () => _editPlayerName(context, p.id, p.name) : null,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fouledOut ? AppColors.danger : AppColors.text)),
                          if (fouledOut) const Text(AppStrings.fouledOut, style: TextStyle(fontSize: 10, color: AppColors.danger, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit_outlined, size: 12, color: AppColors.mute),
                  ],
                ),
              ),
            );

            final actions = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  iconSize: 18,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  tooltip: AppStrings.commitFoul,
                  onPressed: enabled && !fouledOut ? () => _foulOptions(context, p) : null,
                  icon: Icon(Icons.sports_handball, color: fouledOut ? AppColors.mute : AppColors.text),
                ),
                IconButton(
                  iconSize: 18,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  tooltip: AppStrings.substitute,
                  onPressed: enabled ? () => _sub(context, p.id) : null,
                  icon: const Icon(Icons.swap_horiz, color: AppColors.text),
                ),
              ],
            );
            final chips = Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _chip('${p.points} ${AppStrings.pointWord}', color, onTap: enabled ? () => _addPlayerPoints(context, p) : null, onLongPress: (enabled && p.points > 0) ? () { c.addPoints(team, -1, playerId: p.id); } : null, tooltip: AppStrings.removePointAction),
                _chip('${p.fouls} ${AppStrings.foulWord}', fouledOut ? AppColors.danger : AppColors.mute, onTap: enabled && !fouledOut ? () => _foulOptions(context, p) : null, onLongPress: enabled ? () => _removeFoul(context, p) : null, tooltip: AppStrings.commitFoul),
              ],
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: playerNameWidget),
                      actions,
                    ],
                  ),
                  const SizedBox(height: 4),
                  chips,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: playerNameWidget),
                chips,
                const SizedBox(width: 4),
                actions,
              ],
            );
          },
        ),
      )),
      Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          dense: true,
          title: Text('${AppStrings.bench} (${roster.benchPlayers.length})', style: const TextStyle(fontSize: 13, color: AppColors.mute, fontWeight: FontWeight.w600)),
          children: roster.benchPlayers.map((p) => Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(color: AppColors.panelAlt.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: enabled ? () => _editPlayerName(context, p.id, p.name) : null,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit_outlined, size: 12, color: AppColors.mute),
                        ],
                      ),
                    ),
                  ),
                ),
                _chip('${p.points} ${AppStrings.pointWord}', color, onTap: enabled ? () => _addPlayerPoints(context, p) : null),
                const SizedBox(width: 4),
                _chip('${p.fouls} ${AppStrings.foulWord}', p.fouls >= 5 ? AppColors.danger : AppColors.mute, onTap: enabled ? () => _foulOptions(context, p) : null, onLongPress: enabled ? () => _removeFoul(context, p) : null),
              ],
            ),
          )).toList(),
        ),
      ),
    ]);
  }

  Widget _chip(String text, Color color, {VoidCallback? onTap, VoidCallback? onLongPress, String? tooltip}) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
    );
    if (onTap == null && onLongPress == null) return child;
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(8),
        child: child,
      ),
    );
  }

  Future<void> _editPlayerName(BuildContext context, String playerId, String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actionsPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        title: const Text(AppStrings.editPlayerName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 320,
          child: TextField(
            controller: ctrl,
            autofocus: true,
            maxLength: 18,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: currentName,
              counterText: '',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text(AppStrings.save, style: TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (newName != null && newName.trim().isNotEmpty) {
      c.renamePlayer(team, playerId, newName.trim());
    }
  }

  Future<void> _sub(BuildContext context, String outId, {bool force = false}) async {
    final roster = c.state.rosters[team];
    final bench = roster.benchPlayers.where((p) => p.fouls < 5).toList();
    if (bench.isEmpty) {
      if (force && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.fouledOut)));
      }
      return;
    }
    final inId = await showModalBottomSheet<String>(
      context: context,
      isDismissible: !force,
      enableDrag: !force,
      backgroundColor: AppColors.panel,
      builder: (ctx) => SafeArea(child: ListView(shrinkWrap: true, children: [
        Padding(padding: const EdgeInsets.all(16), child: Text(force ? AppStrings.fouledOut : AppStrings.selectSub, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        if (force) const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('اختر بديلًا للاعب الذي أكمل 5 أخطاء', style: TextStyle(color: AppColors.mute))),
        ...bench.map((p) => ListTile(title: Text(p.name), subtitle: Text('${p.fouls} ${AppStrings.foulWord}'), onTap: () => Navigator.pop(ctx, p.id))),
      ])),
    );
    if (inId != null) c.substitutePlayer(team, outId, inId);
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color; _DashedLinePainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) { final paint = Paint()..color = color..strokeWidth = 1; const dash = 5.0, gap = 4.0; double x = 0; while (x < size.width) { canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint); x += dash + gap; } }
  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => oldDelegate.color != color;
}