import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'ring_check_painter.dart';
import 'splash_badge_layer.dart';
import 'splash_timeline.dart';

/// Composites the शाब्बास emblem for the in-app splash: rings, wordmark,
/// check, sparkles and the 6 feature badges, stacked bottom-to-top exactly
/// as in Shabbas-Brand-Kit/01-logo/shabbas-emblem.svg. Pass [ms] = 0 and
/// [animate] = false to render the finished, static emblem (reduced-motion
/// fallback).
class SplashEmblem extends StatelessWidget {
  final double emblemSize;
  final double deviceScale;
  final double ms;
  final bool animate;

  const SplashEmblem({
    super.key,
    required this.emblemSize,
    required this.deviceScale,
    required this.ms,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final ringT = animate
        ? Curves.easeOut.transform(SplashTimeline.progress(ms, SplashTimeline.rings))
        : 1.0;
    final checkT = animate
        ? Curves.easeOut.transform(SplashTimeline.progress(ms, SplashTimeline.check))
        : 1.0;
    final wordmarkT = animate
        ? Curves.easeOut.transform(SplashTimeline.progress(ms, SplashTimeline.wordmark))
        : 1.0;

    return SizedBox(
      width: emblemSize,
      height: emblemSize,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(emblemSize, emblemSize),
            painter: RingCheckPainter(ringProgress: ringT, checkProgress: 0),
          ),
          Opacity(
            opacity: wordmarkT,
            child: Transform.translate(
              offset: Offset(0, (1 - wordmarkT) * 16 * deviceScale),
              child: SvgPicture.asset(
                'assets/brand/splash/02-wordmark.svg',
                width: emblemSize,
                height: emblemSize,
              ),
            ),
          ),
          CustomPaint(
            size: Size(emblemSize, emblemSize),
            painter: RingCheckPainter(ringProgress: 0, checkProgress: checkT),
          ),
          _SparkleLayer(emblemSize: emblemSize, ms: ms, animate: animate),
          if (animate)
            for (final spec in splashBadges)
              SplashBadgeLayer(spec: spec, emblemSize: emblemSize, deviceScale: deviceScale, ms: ms)
          else
            for (final spec in splashBadges)
              SizedBox(
                width: emblemSize,
                height: emblemSize,
                child: SvgPicture.asset(spec.asset, width: emblemSize, height: emblemSize),
              ),
        ],
      ),
    );
  }
}

class _SparkleLayer extends StatelessWidget {
  final double emblemSize;
  final double ms;
  final bool animate;

  const _SparkleLayer({required this.emblemSize, required this.ms, required this.animate});

  @override
  Widget build(BuildContext context) {
    double scale = 1.0;
    if (animate) {
      if (ms < SplashTimeline.sparkleStart) {
        scale = 0;
      } else {
        final loopMs = (ms - SplashTimeline.sparkleStart) % SplashTimeline.sparkleLoopMs;
        final t = loopMs / SplashTimeline.sparkleLoopMs;
        scale = t < 0.5
            ? Curves.easeOut.transform(t / 0.5) * 1.25
            : 1.25 - (Curves.easeIn.transform((t - 0.5) / 0.5) * 0.25);
      }
    }
    return Transform.scale(
      scale: scale,
      alignment: const Alignment(0.04, -0.2),
      child: SizedBox(
        width: emblemSize,
        height: emblemSize,
        child: SvgPicture.asset('assets/brand/splash/04-sparkles.svg', width: emblemSize, height: emblemSize),
      ),
    );
  }
}
