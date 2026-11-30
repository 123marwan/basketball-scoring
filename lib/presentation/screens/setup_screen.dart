import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/game_config.dart';
import '../widgets/painters/hoop_painter.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  final GameConfig? initial;
  const SetupScreen({super.key, this.initial});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> with SingleTickerProviderStateMixin {
  late final TextEditingController _aCtrl; late final TextEditingController _bCtrl;
  late int _quarter; late int _ot; late int _timeouts;
  late ScoreInputMode _scoreInputMode;
  late final AnimationController _ballCtrl; late final Animation<double> _ballAnim;

  @override
  void initState() {
    super.initState();
    final init = widget.initial;
    _aCtrl = TextEditingController(text: init?.nameA ?? '');
    _bCtrl = TextEditingController(text: init?.nameB ?? '');
    _quarter = init?.quarterMinutes ?? 10; _ot = init?.overtimeMinutes ?? 5; _timeouts = init?.timeoutsPerTeam ?? 5; _scoreInputMode = init?.scoreInputMode ?? ScoreInputMode.scroll;
    _ballCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _ballAnim = CurvedAnimation(parent: _ballCtrl, curve: Curves.bounceOut);
    _ballCtrl.forward();
    _aCtrl.addListener(() => setState(() {})); _bCtrl.addListener(() => setState(() {}));
  }
  @override
  void dispose() { _aCtrl.dispose(); _bCtrl.dispose(); _ballCtrl.dispose(); super.dispose(); }

  void _start() {
    var nameA = _aCtrl.text.trim(); var nameB = _bCtrl.text.trim();
    if (nameA.isEmpty) nameA = AppStrings.teamA; if (nameB.isEmpty) nameB = AppStrings.teamB;
    if (nameA == nameB) nameB = '$nameB (2)';
    final config = GameConfig(nameA: nameA, nameB: nameB, quarterMinutes: _quarter, overtimeMinutes: _ot, timeoutsPerTeam: _timeouts, scoreInputMode: _scoreInputMode);
    Navigator.of(context).pushReplacement(PageRouteBuilder(transitionDuration: const Duration(milliseconds: 400), pageBuilder: (_, __, ___) => GameScreen(config: config), transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child)));
  }

  InputDecoration _dec(String hint, Color focusColor, TextEditingController ctrl) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: AppColors.mute), counterText: '', filled: true, fillColor: AppColors.panel,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: focusColor, width: 1.5)),
    suffixIcon: ctrl.text.isNotEmpty ? IconButton(tooltip: AppStrings.clear, icon: const Icon(Icons.clear, size: 18, color: AppColors.mute), onPressed: () { ctrl.clear(); setState(() {}); }) : null,
  );

  Widget _chips(List<int> values, int selected, ValueChanged<int> onSelected, String Function(int) label) => Wrap(spacing: 8, runSpacing: 8, children: values.map((v) {
    final sel = v == selected;
    return ChoiceChip(label: Text(label(v)), selected: sel, onSelected: (_) => setState(() => onSelected(v)), selectedColor: AppColors.text, backgroundColor: AppColors.panelAlt, labelStyle: TextStyle(color: sel ? AppColors.bg : AppColors.text, fontWeight: FontWeight.w700), side: BorderSide(color: sel ? AppColors.text : AppColors.line), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), showCheckmark: false);
  }).toList());

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations; final size = MediaQuery.of(context).size; final hoopWidth = math.min(220.0, size.width * 0.6);
    return Scaffold(
      backgroundColor: AppColors.bg, resizeToAvoidBottomInset: true,
      body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.s16), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        AnimatedBuilder(animation: _ballAnim, builder: (context, _) => SizedBox(width: hoopWidth, height: hoopWidth * 0.8, child: CustomPaint(painter: HoopPainter(ballProgress: reduce ? 1.0 : _ballAnim.value, orange: AppColors.orange)))),
        const SizedBox(height: AppSpacing.s16),
        Directionality(textDirection: TextDirection.ltr, child: RichText(text: const TextSpan(style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900), children: [TextSpan(text: '00', style: TextStyle(color: AppColors.orange)), TextSpan(text: ' : ', style: TextStyle(color: AppColors.text)), TextSpan(text: '00', style: TextStyle(color: AppColors.teal))]))),
        const SizedBox(height: AppSpacing.s24),
        const Text(AppStrings.setupWhoPlays, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        const Text(AppStrings.setupEnterNames, style: TextStyle(fontSize: 14, color: AppColors.mute), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.s16),
        TextField(controller: _aCtrl, autofocus: false, textAlign: TextAlign.center, maxLength: 18, textInputAction: TextInputAction.next, style: const TextStyle(fontWeight: FontWeight.w500), decoration: _dec(AppStrings.setupTeamAHint, AppColors.orange, _aCtrl)),
        const SizedBox(height: AppSpacing.s12),
        TextField(controller: _bCtrl, autofocus: false, textAlign: TextAlign.center, maxLength: 18, textInputAction: TextInputAction.done, onSubmitted: (_) => _start(), style: const TextStyle(fontWeight: FontWeight.w500), decoration: _dec(AppStrings.setupTeamBHint, AppColors.teal, _bCtrl)),
        const SizedBox(height: AppSpacing.s16),
        Container(width: double.infinity, padding: const EdgeInsets.all(AppSpacing.s16), decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(AppStrings.setupQuarterDuration, style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8),
          _chips(const [5,8,10,12], _quarter, (v) => _quarter = v, (v) => '$v ${AppStrings.minutesShort}'),
          const SizedBox(height: AppSpacing.s16),
          const Text(AppStrings.setupOtDuration, style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8),
          _chips(const [3,5], _ot, (v) => _ot = v, (v) => '$v ${AppStrings.minutesShort}'),
          const SizedBox(height: AppSpacing.s16),
          const Text(AppStrings.setupTimeouts, style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8),
          _chips(const [3,5], _timeouts, (v) => _timeouts = v, (v) => '$v'),
          const SizedBox(height: AppSpacing.s16),
          const Text(AppStrings.scoreInputMethod, style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: ScoreInputMode.values.map((m) {
            final sel = m == _scoreInputMode;
            final label = m == ScoreInputMode.scroll ? AppStrings.scrollMode : AppStrings.buttonsMode;
            return ChoiceChip(label: Text(label), selected: sel, onSelected: (_) => setState(() => _scoreInputMode = m), selectedColor: AppColors.text, backgroundColor: AppColors.panelAlt, labelStyle: TextStyle(color: sel ? AppColors.bg : AppColors.text, fontWeight: FontWeight.w700), side: BorderSide(color: sel ? AppColors.text : AppColors.line), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), showCheckmark: false);
          }).toList()),
        ])),
        const SizedBox(height: AppSpacing.s24),
        Material(color: Colors.white, borderRadius: BorderRadius.circular(12), child: InkWell(borderRadius: BorderRadius.circular(12), onTap: _start, child: Container(height: 52, width: double.infinity, alignment: Alignment.center, child: const Text(AppStrings.startMatch, style: TextStyle(color: AppColors.bg, fontSize: 18, fontWeight: FontWeight.w700))))),
      ]))))),
    );
  }
}