import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Shabbas wordmark for an app bar, per Shabbas-Brand-Kit/05-app-bar:
/// 32 dp/pt tall, navy-on-light by default or cream-on-navy for a dark bar.
class ShabbasAppBarLogo extends StatelessWidget {
  final bool onDark;
  final double height;

  const ShabbasAppBarLogo({super.key, this.onDark = false, this.height = 32});

  @override
  Widget build(BuildContext context) {
    final asset = onDark
        ? 'assets/brand/appbar/appbar-logo-dark.svg'
        : 'assets/brand/appbar/appbar-logo-light.svg';
    return SvgPicture.asset(asset, height: height, alignment: Alignment.centerLeft);
  }
}
