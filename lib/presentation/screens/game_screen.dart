import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/game_config.dart';
import '../../domain/enums/game_status.dart';
import '../controllers/game_controller.dart';
import '../widgets/game/clock_panel.dart';
import '../widgets/game/quarter_selector.dart';
import '../widgets/game/result_dialog.dart';
import '../widgets/game/score_table.dart';
import '../widgets/painters/court_background.dart';
import '../widgets/team/team_card.dart';
import 'setup_screen.dart';

class GameScreen extends StatefulWidget {
  final GameConfig config;
  const GameScreen({super.key, required this.config});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController c;
  bool _resultShown = false;
  bool _timeUpSnackShownForPeriod = false;
  int _snackPeriod = -1;

  @override
  void initState() { super.initState(); c = GameController(widget.config); c.addListener(_onChange); }

  void _onChange() {
    if (!mounted) return;
    final s = c.state;
    if (s.status == GameStatus.finished && !_resultShown) {
      _resultShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showResult());
    }
    if (s.status == GameStatus.timeUp) {
      if (_snackPeriod != s.current) { _snackPeriod = s.current; _timeUpSnackShownForPeriod = false; }
      if (!_timeUpSnackShownForPeriod) {
        _timeUpSnackShownForPeriod = true;
        WidgetsBinding.instance.addPostFrameCallback((_) { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.quarterEndedSnack), duration: Duration(seconds: 2))); });
      }
    } else if (s.status == GameStatus.ready) { _timeUpSnackShownForPeriod = false; _snackPeriod = s.current; }
  }

  void _showResult() {
    final s = c.state;
    if (s.result == null) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultDialogView(
        state: s,
        onNew: () { Navigator.of(context).pop(); _goNewMatch(); },
      ),
    );
  }

  bool get _started {
    final s = c.state; return s.status != GameStatus.ready || s.totals.any((e) => e > 0) || s.periods.any((p) => p.a > 0 || p.b > 0 || p.foulsA > 0 || p.foulsB > 0) || s.timeoutsUsed.any((t) => t.any((u) => u)) || s.current > 0;
  }

  Future<bool> _confirmExit() async {
    if (!_started || c.state.status == GameStatus.finished) return true;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text(AppStrings.exitMatchTitle), content: const Text(AppStrings.exitMatchBody), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.continueMatch)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(AppStrings.exit))]));
    return ok == true;
  }
  Future<void> _confirmResetPeriod() async { final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text(AppStrings.resetPeriodTitle), content: const Text(AppStrings.resetPeriodBody), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(AppStrings.confirm))])); if (ok == true) c.resetPeriod(); }
  Future<void> _confirmResetGame() async { final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text(AppStrings.resetMatchTitle), content: const Text(AppStrings.resetMatchBody), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(AppStrings.confirm))])); if (ok == true) { _resultShown = false; c.resetGame(); } }
  Future<void> _confirmNewMatch() async { if (_started && c.state.status != GameStatus.finished) { final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text(AppStrings.exitMatchTitle), content: const Text(AppStrings.exitMatchBody), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.continueMatch)), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(AppStrings.exit))])); if (ok != true) return; } _goNewMatch(); }
  void _goNewMatch() { final s = c.state; final cfg = GameConfig(nameA: s.nameA, nameB: s.nameB, quarterMinutes: s.config.quarterMinutes, overtimeMinutes: s.config.overtimeMinutes, timeoutsPerTeam: s.config.timeoutsPerTeam); Navigator.of(context).pushReplacement(PageRouteBuilder(transitionDuration: const Duration(milliseconds: 400), pageBuilder: (_, __, ___) => SetupScreen(initial: cfg), transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child))); }

  void _applyOrientation(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  @override
  void didChangeDependencies() { super.didChangeDependencies(); _applyOrientation(context); }
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    c.removeListener(_onChange);
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false, onPopInvokedWithResult: (didPop, result) async { if (didPop) return; final nav = Navigator.of(context); if (await _confirmExit()) { if (mounted) nav.pop(); } }, child: ListenableBuilder(listenable: c, builder: (context, _) {
      final s = c.state;
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0, title: const Text(AppStrings.gameTitle),
          actions: [
            IconButton(tooltip: AppStrings.undo, onPressed: c.canUndo ? c.undo : null, icon: const Icon(Icons.undo)),
            Center(child: Padding(padding: const EdgeInsetsDirectional.only(start: 4, end: 4), child: Text('${AppStrings.quarterDurationLabel} ${s.config.quarterMinutes} ${AppStrings.minutesShort}', style: const TextStyle(fontSize: 12, color: AppColors.mute)))),
            PopupMenuButton<String>(onSelected: (v) { if (v == 'rp') _confirmResetPeriod(); if (v == 'rg') _confirmResetGame(); if (v == 'nm') _confirmNewMatch(); }, itemBuilder: (_) => const [PopupMenuItem(value: 'rp', child: Text(AppStrings.resetPeriod)), PopupMenuItem(value: 'rg', child: Text(AppStrings.resetMatch)), PopupMenuItem(value: 'nm', child: Text(AppStrings.newMatch))]),
          ],
        ),
        floatingActionButton: s.status == GameStatus.finished ? FloatingActionButton.extended(onPressed: _showResult, backgroundColor: AppColors.orange, foregroundColor: AppColors.bg, label: const Text(AppStrings.showResult, style: TextStyle(fontWeight: FontWeight.w700)), icon: const Icon(Icons.emoji_events)) : null,
        body: Stack(children: [
          Positioned.fill(child: LayoutBuilder(builder: (context, cons) => CustomPaint(painter: CourtBackgroundPainter(drawVertical: cons.maxWidth >= 720)))),
          SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.s16), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: LayoutBuilder(builder: (context, cons) {
            final wide = cons.maxWidth >= 550;
            final cards = wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: TeamCard(team: 0, color: AppColors.orange, c: c)), const SizedBox(width: AppSpacing.s12), SizedBox(width: 220, child: ClockPanel(c: c)), const SizedBox(width: AppSpacing.s12), Expanded(flex: 3, child: TeamCard(team: 1, color: AppColors.teal, c: c))])
              : Column(children: [ClockPanel(c: c), const SizedBox(height: AppSpacing.s12), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: TeamCard(team: 0, color: AppColors.orange, c: c)), const SizedBox(width: AppSpacing.s12), Expanded(child: TeamCard(team: 1, color: AppColors.teal, c: c))])]);
            return Column(children: [cards, const SizedBox(height: 20), QuarterSelector(c: c), const SizedBox(height: 20), ScoreTableWidget(c: c), const SizedBox(height: 24)]);
          }))))),
        ]),
      );
    }));
  }
}