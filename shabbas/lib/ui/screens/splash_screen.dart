import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/profile_repository.dart';
import '../../theme/shabbas_colors.dart';
import '../widgets/splash/splash_emblem.dart';
import '../widgets/splash/splash_timeline.dart';
import 'profile_setup_screen.dart';
import 'week_meal_plan_screen.dart';

/// Shown straight after launch. Plays the animated शाब्बास emblem for
/// about 4s (Shabbas-Brand-Kit/04-splash-screen) then navigates home.
/// Skips the animation for a 1s static final frame when the OS "reduce
/// motion" setting is on.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: SplashTimeline.totalMs),
    );
  }

  void _startAndScheduleNavigation(bool reduceMotion) {
    if (reduceMotion) {
      Future.delayed(const Duration(milliseconds: 1000), _goHome);
      return;
    }
    _controller.forward();
    Future.delayed(const Duration(milliseconds: SplashTimeline.totalMs + 300), _goHome);
  }

  Future<void> _goHome() async {
    final profile = await const ProfileRepository().load();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => profile == null
            ? const ProfileSetupScreen()
            : WeekMealPlanScreen(today: DateTime.now(), profile: profile),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (_reduceMotion == null) {
      _reduceMotion = reduceMotion;
      _startAndScheduleNavigation(reduceMotion);
    }

    final screenSize = MediaQuery.of(context).size;
    final deviceScale = screenSize.width / 390;
    final emblemSize = (screenSize.shortestSide * 0.56).clamp(180.0, 360.0);

    return Scaffold(
      backgroundColor: ShabbasColors.cream,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: reduceMotion
                      ? SplashEmblem(emblemSize: emblemSize, deviceScale: deviceScale, ms: 0, animate: false)
                      : AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            final ms = _controller.value * SplashTimeline.totalMs;
                            return SplashEmblem(emblemSize: emblemSize, deviceScale: deviceScale, ms: ms);
                          },
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: reduceMotion
                    ? const _TaglinePill(opacity: 1, rise: 0)
                    : AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          final ms = _controller.value * SplashTimeline.totalMs;
                          final t = Curves.easeOut
                              .transform(SplashTimeline.progress(ms, SplashTimeline.taglinePill));
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _TaglinePill(opacity: t, rise: (1 - t) * 16 * deviceScale),
                              const SizedBox(height: 20),
                              _LoadingDots(ms: ms, deviceScale: deviceScale),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaglinePill extends StatelessWidget {
  final double opacity;
  final double rise;

  const _TaglinePill({required this.opacity, required this.rise});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, rise),
        child: SvgPicture.asset('assets/brand/logo/shabbas-tagline-pill.svg', height: 48),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  final double ms;
  final double deviceScale;

  const _LoadingDots({required this.ms, required this.deviceScale});

  static const _colors = [ShabbasColors.navy, ShabbasColors.amber, ShabbasColors.orange];

  @override
  Widget build(BuildContext context) {
    if (ms < SplashTimeline.dotsStart) return const SizedBox(height: 12);

    final loopMs = (ms - SplashTimeline.dotsStart) % SplashTimeline.dotsLoopMs;
    final t = loopMs / SplashTimeline.dotsLoopMs;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_colors.length, (i) {
        final phase = (t - i * 0.2) % 1.0;
        final bounce = phase < 0.5 ? math.sin(phase * 2 * math.pi) : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Transform.translate(
            offset: Offset(0, -bounce * 8 * deviceScale),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: _colors[i], shape: BoxShape.circle),
            ),
          ),
        );
      }),
    );
  }
}

