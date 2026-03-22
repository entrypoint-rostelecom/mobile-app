import 'package:flutter/material.dart';

import 'rt_design_tokens.dart';

class AppColors {
  const AppColors({
    required this.fill1,
    required this.fill1Dis,
    required this.fill2,
    required this.fill2Dis,
    required this.fill3,
    required this.fill3Dis,
    required this.bg1,
    required this.bg1Press,
    required this.bg2,
    required this.bg2Press,
    required this.bg3,
    required this.bg3Press,
    required this.bg3Dis,
    required this.bg4,
    required this.bg4Press,
    required this.bg4Dis,
    required this.border1,
    required this.border2,
    required this.border3,
    required this.primary,
    required this.primaryPress,
    required this.primaryDis,
    required this.negative,
    required this.negativePress,
    required this.negativeDis,
    required this.warning,
    required this.warningPress,
    required this.warningDis,
    required this.positive,
    required this.positivePress,
    required this.positiveDis,
    required this.fade,
    this.white = RTColors.white,
    this.black = RTColors.black,
    this.whiteDis = const Color(0x80FFFFFF),
  });

  final Color white;
  final Color black;
  final Color fill1;
  final Color fill1Dis;
  final Color fill2;
  final Color fill2Dis;
  final Color fill3;
  final Color fill3Dis;
  final Color bg1;
  final Color bg1Press;
  final Color bg2;
  final Color bg2Press;
  final Color bg3;
  final Color bg3Press;
  final Color bg3Dis;
  final Color bg4;
  final Color bg4Press;
  final Color bg4Dis;
  final Color border1;
  final Color border2;
  final Color border3;
  final Color primary;
  final Color primaryPress;
  final Color primaryDis;
  final Color negative;
  final Color negativePress;
  final Color negativeDis;
  final Color warning;
  final Color warningPress;
  final Color warningDis;
  final Color positive;
  final Color positivePress;
  final Color positiveDis;
  final Color fade;
  final Color whiteDis;

  static const AppColors light = AppColors(
    fill1: RTColors.black,
    fill1Dis: RTColors.neutral400,
    fill2: RTColors.neutral600,
    fill2Dis: RTColors.neutral500,
    fill3: RTColors.neutral500,
    fill3Dis: RTColors.neutral400,
    bg1: RTColors.white,
    bg1Press: RTColors.neutral100,
    bg2: RTColors.neutral50,
    bg2Press: RTColors.neutral100,
    bg3: RTColors.neutral100,
    bg3Press: RTColors.neutral200,
    bg3Dis: RTColors.neutral100,
    bg4: RTColors.neutral200,
    bg4Press: RTColors.neutral300,
    bg4Dis: RTColors.neutral200,
    border1: RTColors.neutral100,
    border2: RTColors.neutral200,
    border3: RTColors.neutral300,
    primary: RTColors.purple,
    primaryPress: RTColors.controlPrimaryHover,
    primaryDis: Color(0x667700FF),
    negative: RTColors.error,
    negativePress: Color(0xFFB91C1C),
    negativeDis: Color(0x66DC2626),
    warning: RTColors.warning,
    warningPress: Color(0xFFEA580C),
    warningDis: Color(0x66F97316),
    positive: RTColors.success,
    positivePress: Color(0xFF15803D),
    positiveDis: Color(0x6616A34A),
    fade: Color(0x80101828),
  );

  static const AppColors dark = AppColors(
    fill1: RTColors.neutral50,
    fill1Dis: RTColors.neutral500,
    fill2: RTColors.neutral300,
    fill2Dis: RTColors.neutral400,
    fill3: RTColors.neutral400,
    fill3Dis: RTColors.neutral500,
    bg1: RTColors.neutral900,
    bg1Press: RTColors.neutral800,
    bg2: Color(0xFF0D1527),
    bg2Press: RTColors.neutral800,
    bg3: RTColors.neutral800,
    bg3Press: RTColors.neutral700,
    bg3Dis: RTColors.neutral800,
    bg4: RTColors.neutral700,
    bg4Press: RTColors.neutral600,
    bg4Dis: RTColors.neutral700,
    border1: RTColors.neutral800,
    border2: RTColors.neutral700,
    border3: RTColors.neutral600,
    primary: RTColors.purple,
    primaryPress: RTColors.controlPrimaryActive,
    primaryDis: Color(0x667700FF),
    negative: Color(0xFFEF4444),
    negativePress: RTColors.error,
    negativeDis: Color(0x66EF4444),
    warning: RTColors.warning,
    warningPress: Color(0xFFEA580C),
    warningDis: Color(0x66F97316),
    positive: RTColors.success,
    positivePress: Color(0xFF15803D),
    positiveDis: Color(0x6616A34A),
    fade: Color(0xA6101828),
  );
}

final ValueNotifier<AppColors> currentColors = ValueNotifier(AppColors.light);

class AppColorsExt {
  static AppColors get c => currentColors.value;

  static Color get white => c.white;
  static Color get black => c.black;

  static Color get fill1 => c.fill1;
  static Color get fill1Dis => c.fill1Dis;
  static Color get fill2 => c.fill2;
  static Color get fill2Dis => c.fill2Dis;
  static Color get fill3 => c.fill3;
  static Color get fill3Dis => c.fill3Dis;

  static Color get bg1 => c.bg1;
  static Color get bg1Press => c.bg1Press;
  static Color get bg2 => c.bg2;
  static Color get bg2Press => c.bg2Press;
  static Color get bg3 => c.bg3;
  static Color get bg3Press => c.bg3Press;
  static Color get bg3Dis => c.bg3Dis;
  static Color get bg4 => c.bg4;
  static Color get bg4Press => c.bg4Press;
  static Color get bg4Dis => c.bg4Dis;

  static Color get border1 => c.border1;
  static Color get border2 => c.border2;
  static Color get border3 => c.border3;

  static Color get primary => c.primary;
  static Color get primaryPress => c.primaryPress;
  static Color get primaryDis => c.primaryDis;

  static Color get negative => c.negative;
  static Color get negativePress => c.negativePress;
  static Color get negativeDis => c.negativeDis;

  static Color get warning => c.warning;
  static Color get warningPress => c.warningPress;
  static Color get warningDis => c.warningDis;

  static Color get positive => c.positive;
  static Color get positivePress => c.positivePress;
  static Color get positiveDis => c.positiveDis;

  static Color get fade => c.fade;
  static Color get whiteDis => c.whiteDis;
}
