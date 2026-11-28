import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/painters/ball_painter.dart';
import 'setup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 2600), _goNext);
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true; _timer?.cancel();
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => const SetupScreen(),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  void dispose() { _timer?.cancel(); _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedBuilder(animation: _anim, builder: (context, child) {
            final dy = reduce ? 0.0 : -22.0 * _anim.value;
            return Transform.translate(offset: Offset(0, dy), child: child);
          }, child: SizedBox(width: 140, height: 140, child: CustomPaint(painter: BallPainter(orange: AppColors.orange)))),
          const SizedBox(height: 32),
          const Text(AppStrings.appTitle, style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.text)),
          const SizedBox(height: 8),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: Text(AppStrings.splashSubtitle, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.mute), textAlign: TextAlign.center)),
          const SizedBox(height: 24),
          const Text(AppStrings.splashTap, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.orange)),
        ])),
      ),
    );
  }
}