import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'splash_timeline.dart';

/// One feature badge's pop-in / hop / orbit-and-spin / fly-to-ring motion,
/// per Shabbas-Brand-Kit/04-splash-screen/README.md. The badge SVG already
/// draws the badge at its correct final (ring) position within the shared
/// 1000x1000 box, so this widget only needs to add a translate/rotate/scale
/// on top that collapses to identity once the fly-in settles.
class SplashBadgeLayer extends StatelessWidget {
  final SplashBadgeSpec spec;
  final double emblemSize;
  final double deviceScale;
  final double ms;

  const SplashBadgeLayer({
    super.key,
    required this.spec,
    required this.emblemSize,
    required this.deviceScale,
    required this.ms,
  });

  @override
  Widget build(BuildContext context) {
    final dir = spec.clockwise ? 1.0 : -1.0;

    final popT = Curves.easeOut.transform(SplashTimeline.progress(ms, SplashTimeline.badgePop));
    final scalePop = 0.9 * popT;

    final hopT = SplashTimeline.progress(ms, SplashTimeline.badgeHop);
    final hopBump = -40 * deviceScale * math.sin(math.pi * hopT);

    final loopT = SplashTimeline.progress(ms, SplashTimeline.badgeLoop);
    final loopAngle = dir * loopT * 2 * 2 * math.pi;
    final loopRadius = 48 * deviceScale;
    final loopOffset = Offset(loopRadius * math.sin(loopAngle), -loopRadius * (1 - math.cos(loopAngle)));
    final spinAngle = dir * loopT * 4 * math.pi; // 720 deg

    final flyT = Curves.easeInOut.transform(SplashTimeline.progress(ms, SplashTimeline.badgeFly));
    final scaleFly = Curves.easeOutBack.transform(flyT);

    final scattered = Offset(spec.startDx * deviceScale, spec.startDy * deviceScale + hopBump) + loopOffset;
    final restingOffset = Offset.lerp(scattered, Offset.zero, flyT)!;

    final scale = flyT > 0 ? (0.9 + 0.1 * scaleFly) : scalePop;

    final badgeAlignment = Alignment(spec.finalDx / (500), spec.finalDy / (500));

    return Transform.translate(
      offset: restingOffset,
      child: Transform.rotate(
        angle: spinAngle,
        alignment: badgeAlignment,
        child: Transform.scale(
          scale: scale,
          alignment: badgeAlignment,
          child: SizedBox(
            width: emblemSize,
            height: emblemSize,
            child: SvgPicture.asset(spec.asset, width: emblemSize, height: emblemSize),
          ),
        ),
      ),
    );
  }
}
