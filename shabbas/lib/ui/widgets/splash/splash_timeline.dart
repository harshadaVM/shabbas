/// Timings from Shabbas-Brand-Kit/04-splash-screen/README.md's "Animation
/// timeline" table, expressed as fractions of [totalMs] (the length of the
/// master AnimationController). Loop phases (sparkle twinkle, loading dots)
/// are driven by their own separate repeating controllers started at their
/// `start` time below.
class SplashTimeline {
  SplashTimeline._();

  static const totalMs = 4300;

  static const badgePop = (start: 0, end: 250);
  static const badgeHop = (start: 250, end: 650);
  static const badgeLoop = (start: 650, end: 2200);
  static const badgeFly = (start: 2350, end: 2900);
  static const rings = (start: 2800, end: 3700);
  static const wordmark = (start: 2700, end: 3300);
  static const check = (start: 3200, end: 3650);
  static const sparkleStart = 3600;
  static const sparkleLoopMs = 1600;
  static const taglinePill = (start: 3700, end: 4300);
  static const dotsStart = 4000;
  static const dotsLoopMs = 1200;

  /// Local progress of [ms] within [phase], clamped to [0, 1].
  static double progress(double ms, ({int start, int end}) phase) {
    final span = phase.end - phase.start;
    if (span <= 0) return 1;
    return ((ms - phase.start) / span).clamp(0.0, 1.0);
  }
}

/// One badge's identity, its scattered start spot (390x844 reference frame,
/// relative to the emblem centre) and whether it spins/orbits clockwise.
/// Source: Shabbas-Brand-Kit/04-splash-screen/README.md badge start offsets
/// table (emblem centre at 195,325) and animation-layers/README.txt badge
/// centres (emblem centre at 500,500 in the shared 1000x1000 box).
class SplashBadgeSpec {
  final String asset;
  final double startDx;
  final double startDy;
  final double finalDx;
  final double finalDy;
  final bool clockwise;

  const SplashBadgeSpec({
    required this.asset,
    required this.startDx,
    required this.startDy,
    required this.finalDx,
    required this.finalDy,
    required this.clockwise,
  });
}

const splashBadges = <SplashBadgeSpec>[
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-cycle.svg',
    startDx: 90 - 195,
    startDy: 120 - 325,
    finalDx: 500 - 500,
    finalDy: 184 - 500,
    clockwise: true,
  ),
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-water.svg',
    startDx: 318 - 195,
    startDy: 205 - 325,
    finalDx: 774 - 500,
    finalDy: 342 - 500,
    clockwise: false,
  ),
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-steps.svg',
    startDx: 312 - 195,
    startDy: 640 - 325,
    finalDx: 774 - 500,
    finalDy: 658 - 500,
    clockwise: true,
  ),
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-medicine.svg',
    startDx: 200 - 195,
    startDy: 745 - 325,
    finalDx: 500 - 500,
    finalDy: 816 - 500,
    clockwise: false,
  ),
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-checklist.svg',
    startDx: 70 - 195,
    startDy: 560 - 325,
    finalDx: 226 - 500,
    finalDy: 658 - 500,
    clockwise: true,
  ),
  SplashBadgeSpec(
    asset: 'assets/brand/splash/05-badge-diet.svg',
    startDx: 78 - 195,
    startDy: 380 - 325,
    finalDx: 226 - 500,
    finalDy: 342 - 500,
    clockwise: false,
  ),
];
