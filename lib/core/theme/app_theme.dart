import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

class AppTheme {
  static ThemeData get current => currentColors.value.themeData;

  static ThemeData get light => AppColors.light.themeData;
  static ThemeData get dark => AppColors.dark.themeData;
}

extension AppColorsTheme on AppColors {
  ThemeData get themeData => ThemeData(
    useMaterial3: true,
    brightness: this == AppColors.light ? Brightness.light : Brightness.dark,
    primaryColor: primary,
    scaffoldBackgroundColor: bg2,
    canvasColor: bg2,
    dividerColor: border1,
    iconTheme: IconThemeData(color: fill2),
    cardColor: bg1,
    appBarTheme: AppBarTheme(
      backgroundColor: bg2,
      foregroundColor: fill1,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyles.h1.copyWith(color: fill1),
      iconTheme: IconThemeData(color: fill1),
      actionsIconTheme: IconThemeData(color: fill1),
      shape: const Border(bottom: BorderSide(color: Colors.transparent)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: positive,
      foregroundColor: white,
    ),
    colorScheme: ColorScheme(
      brightness: this == AppColors.light ? Brightness.light : Brightness.dark,
      primary: primary,
      onPrimary: white,
      primaryContainer: primary.withValues(alpha: 0.12),
      onPrimaryContainer: primaryPress,
      secondary: fill1,
      onSecondary: white,
      error: negative,
      onError: white,
      errorContainer: negative.withValues(alpha: 0.12),
      onErrorContainer: negativePress,
      surface: bg2,
      onSurface: fill1,
      surfaceContainerHighest: bg3,
      outline: border2,
      outlineVariant: border3,
      shadow: black.withValues(alpha: 0.2),
      inverseSurface: fill1,
      onInverseSurface: bg1,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyles.h1.copyWith(color: fill1),
      displayMedium: TextStyles.h2.copyWith(color: fill1),
      displaySmall: TextStyles.h3.copyWith(color: fill1),
      headlineLarge: TextStyles.h4.copyWith(color: fill1),
      headlineMedium: TextStyles.textSemi.copyWith(color: fill1),
      headlineSmall: TextStyles.text.copyWith(color: fill1),
      titleLarge: TextStyles.textSmall.copyWith(color: fill1),
      bodyLarge: TextStyles.text.copyWith(color: fill1),
      bodySmall: TextStyles.deskSemi.copyWith(color: fill2),
      labelMedium: TextStyles.textSSemi.copyWith(color: fill1),
      labelSmall: TextStyles.deskSemi.copyWith(color: fill2),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        disabledBackgroundColor: primaryDis,
        disabledForegroundColor: whiteDis,
        textStyle: TextStyles.textSemi,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: primary, width: 1.5),
        foregroundColor: primary,
        textStyle: TextStyles.textSemi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: TextStyles.textSemi,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: bg3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: TextStyles.text.copyWith(color: fill2Dis),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: negative, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border3),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primary,
      unselectedLabelColor: fill2,
      indicator: UnderlineTabIndicator(borderSide: BorderSide(color: primary)),
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: TextStyles.textSemi,
      unselectedLabelStyle: TextStyles.text,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: bg1,
      selectedItemColor: primary,
      unselectedItemColor: fill2,
      selectedLabelStyle: TextStyles.textSmall.copyWith(
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: TextStyles.textSmall,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    cardTheme: CardThemeData(
      color: bg2,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border1, width: 1),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: bg3,
      disabledColor: bg3Dis,
      selectedColor: primary,
      labelStyle: TextStyles.textSemi.copyWith(color: fill1),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: StadiumBorder(side: BorderSide(color: border2)),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: primary,
      inactiveTrackColor: bg4,
      thumbColor: primary,
      overlayColor: primaryDis,
      valueIndicatorColor: primary,
      disabledActiveTrackColor: primaryDis,
      disabledInactiveTrackColor: bg4Dis,
      disabledThumbColor: primaryDis,
    ),
    extensions: [
      CustomButtonTheme(
        primaryBackground: primary,
        primaryText: white,
        primaryDisabledBackground: primaryDis,
        errorBackground: negative,
        errorText: white,
        errorDisabledBackground: negativeDis,
      ),
      this == AppColors.light
          ? AppScreenTheme.light
          : AppScreenTheme.dark,
    ],
  );
}

class AppScreenTheme extends ThemeExtension<AppScreenTheme> {
  const AppScreenTheme({
    required this.settingsBg,
    required this.settingsTile,
    required this.settingsTextPrimary,
    required this.settingsTextSecondary,
    required this.settingsTextTertiary,
    required this.settingsSectionDivider,
    required this.languageActiveBg,
    required this.languageActiveBorder,
    required this.logoutBg,
    required this.logoutText,
    required this.qrGradientStart,
    required this.qrGradientMid,
    required this.qrGradientEnd,
    required this.qrTimerText,
    required this.qrTrackBg,
    required this.qrTrackActive,
    required this.qrCardShadow,
    required this.statusOkBg,
    required this.statusOkBorder,
    required this.statusOkText,
    required this.statusErrorBg,
    required this.statusErrorBorder,
    required this.statusErrorText,
  });

  static const light = AppScreenTheme(
    settingsBg: Color(0xFFF3F4F6),
    settingsTile: Color(0xFFFFFFFF),
    settingsTextPrimary: Color(0xFF101828),
    settingsTextSecondary: Color(0xFF6A7282),
    settingsTextTertiary: Color(0xFF99A1AF),
    settingsSectionDivider: Color(0xFFF3F4F6),
    languageActiveBg: Color(0x1A7700FF),
    languageActiveBorder: Color(0xFF7000FF),
    logoutBg: Color(0xFFFEF2F2),
    logoutText: Color(0xFFE7000B),
    qrGradientStart: Color(0xFF7000FF),
    qrGradientMid: Color(0xFF7300FF),
    qrGradientEnd: Color(0xFF6D00F8),
    qrTimerText: Color(0xFF7000FF),
    qrTrackBg: Color(0xFFE5E7EB),
    qrTrackActive: Color(0xFFFF4F12),
    qrCardShadow: Color(0x1A000000),
    statusOkBg: Color(0x33CDDC39),
    statusOkBorder: Color(0xFFCDDC39),
    statusOkText: Color(0xFF6B7500),
    statusErrorBg: Color(0x20F04545),
    statusErrorBorder: Color(0xFFF04545),
    statusErrorText: Color(0xFFB91C1C),
  );

  static const dark = AppScreenTheme(
    settingsBg: Color(0xFF111316),
    settingsTile: Color(0xFF1B1F24),
    settingsTextPrimary: Color(0xFFE5E7EB),
    settingsTextSecondary: Color(0xFF9CA3AF),
    settingsTextTertiary: Color(0xFF6B7280),
    settingsSectionDivider: Color(0xFF22262B),
    languageActiveBg: Color(0x335C2BE8),
    languageActiveBorder: Color(0xFF8F67FF),
    logoutBg: Color(0xFF3A1A1D),
    logoutText: Color(0xFFFF6B73),
    qrGradientStart: Color(0xFF2D0F57),
    qrGradientMid: Color(0xFF251047),
    qrGradientEnd: Color(0xFF1A1030),
    qrTimerText: Color(0xFFA98BFF),
    qrTrackBg: Color(0xFF374151),
    qrTrackActive: Color(0xFFFF6A2E),
    qrCardShadow: Color(0x66000000),
    statusOkBg: Color(0x33587312),
    statusOkBorder: Color(0xFF9AC42E),
    statusOkText: Color(0xFFC4E56A),
    statusErrorBg: Color(0x334A1D20),
    statusErrorBorder: Color(0xFFEF5A63),
    statusErrorText: Color(0xFFFF8B92),
  );

  final Color settingsBg;
  final Color settingsTile;
  final Color settingsTextPrimary;
  final Color settingsTextSecondary;
  final Color settingsTextTertiary;
  final Color settingsSectionDivider;
  final Color languageActiveBg;
  final Color languageActiveBorder;
  final Color logoutBg;
  final Color logoutText;
  final Color qrGradientStart;
  final Color qrGradientMid;
  final Color qrGradientEnd;
  final Color qrTimerText;
  final Color qrTrackBg;
  final Color qrTrackActive;
  final Color qrCardShadow;
  final Color statusOkBg;
  final Color statusOkBorder;
  final Color statusOkText;
  final Color statusErrorBg;
  final Color statusErrorBorder;
  final Color statusErrorText;

  @override
  AppScreenTheme copyWith({
    Color? settingsBg,
    Color? settingsTile,
    Color? settingsTextPrimary,
    Color? settingsTextSecondary,
    Color? settingsTextTertiary,
    Color? settingsSectionDivider,
    Color? languageActiveBg,
    Color? languageActiveBorder,
    Color? logoutBg,
    Color? logoutText,
    Color? qrGradientStart,
    Color? qrGradientMid,
    Color? qrGradientEnd,
    Color? qrTimerText,
    Color? qrTrackBg,
    Color? qrTrackActive,
    Color? qrCardShadow,
    Color? statusOkBg,
    Color? statusOkBorder,
    Color? statusOkText,
    Color? statusErrorBg,
    Color? statusErrorBorder,
    Color? statusErrorText,
  }) {
    return AppScreenTheme(
      settingsBg: settingsBg ?? this.settingsBg,
      settingsTile: settingsTile ?? this.settingsTile,
      settingsTextPrimary: settingsTextPrimary ?? this.settingsTextPrimary,
      settingsTextSecondary: settingsTextSecondary ?? this.settingsTextSecondary,
      settingsTextTertiary: settingsTextTertiary ?? this.settingsTextTertiary,
      settingsSectionDivider: settingsSectionDivider ?? this.settingsSectionDivider,
      languageActiveBg: languageActiveBg ?? this.languageActiveBg,
      languageActiveBorder: languageActiveBorder ?? this.languageActiveBorder,
      logoutBg: logoutBg ?? this.logoutBg,
      logoutText: logoutText ?? this.logoutText,
      qrGradientStart: qrGradientStart ?? this.qrGradientStart,
      qrGradientMid: qrGradientMid ?? this.qrGradientMid,
      qrGradientEnd: qrGradientEnd ?? this.qrGradientEnd,
      qrTimerText: qrTimerText ?? this.qrTimerText,
      qrTrackBg: qrTrackBg ?? this.qrTrackBg,
      qrTrackActive: qrTrackActive ?? this.qrTrackActive,
      qrCardShadow: qrCardShadow ?? this.qrCardShadow,
      statusOkBg: statusOkBg ?? this.statusOkBg,
      statusOkBorder: statusOkBorder ?? this.statusOkBorder,
      statusOkText: statusOkText ?? this.statusOkText,
      statusErrorBg: statusErrorBg ?? this.statusErrorBg,
      statusErrorBorder: statusErrorBorder ?? this.statusErrorBorder,
      statusErrorText: statusErrorText ?? this.statusErrorText,
    );
  }

  @override
  AppScreenTheme lerp(ThemeExtension<AppScreenTheme>? other, double t) {
    if (other is! AppScreenTheme) {
      return this;
    }
    return AppScreenTheme(
      settingsBg: Color.lerp(settingsBg, other.settingsBg, t)!,
      settingsTile: Color.lerp(settingsTile, other.settingsTile, t)!,
      settingsTextPrimary:
          Color.lerp(settingsTextPrimary, other.settingsTextPrimary, t)!,
      settingsTextSecondary:
          Color.lerp(settingsTextSecondary, other.settingsTextSecondary, t)!,
      settingsTextTertiary:
          Color.lerp(settingsTextTertiary, other.settingsTextTertiary, t)!,
      settingsSectionDivider:
          Color.lerp(settingsSectionDivider, other.settingsSectionDivider, t)!,
      languageActiveBg:
          Color.lerp(languageActiveBg, other.languageActiveBg, t)!,
      languageActiveBorder:
          Color.lerp(languageActiveBorder, other.languageActiveBorder, t)!,
      logoutBg: Color.lerp(logoutBg, other.logoutBg, t)!,
      logoutText: Color.lerp(logoutText, other.logoutText, t)!,
      qrGradientStart: Color.lerp(qrGradientStart, other.qrGradientStart, t)!,
      qrGradientMid: Color.lerp(qrGradientMid, other.qrGradientMid, t)!,
      qrGradientEnd: Color.lerp(qrGradientEnd, other.qrGradientEnd, t)!,
      qrTimerText: Color.lerp(qrTimerText, other.qrTimerText, t)!,
      qrTrackBg: Color.lerp(qrTrackBg, other.qrTrackBg, t)!,
      qrTrackActive: Color.lerp(qrTrackActive, other.qrTrackActive, t)!,
      qrCardShadow: Color.lerp(qrCardShadow, other.qrCardShadow, t)!,
      statusOkBg: Color.lerp(statusOkBg, other.statusOkBg, t)!,
      statusOkBorder: Color.lerp(statusOkBorder, other.statusOkBorder, t)!,
      statusOkText: Color.lerp(statusOkText, other.statusOkText, t)!,
      statusErrorBg: Color.lerp(statusErrorBg, other.statusErrorBg, t)!,
      statusErrorBorder:
          Color.lerp(statusErrorBorder, other.statusErrorBorder, t)!,
      statusErrorText: Color.lerp(statusErrorText, other.statusErrorText, t)!,
    );
  }
}

class CustomButtonTheme extends ThemeExtension<CustomButtonTheme> {
  const CustomButtonTheme({
    required this.primaryBackground,
    required this.primaryText,
    required this.primaryDisabledBackground,
    required this.errorBackground,
    required this.errorText,
    required this.errorDisabledBackground,
  });

  final Color primaryBackground;
  final Color primaryText;
  final Color primaryDisabledBackground;
  final Color errorBackground;
  final Color errorText;
  final Color errorDisabledBackground;

  @override
  CustomButtonTheme copyWith({
    Color? primaryBackground,
    Color? primaryText,
    Color? primaryDisabledBackground,
    Color? errorBackground,
    Color? errorText,
    Color? errorDisabledBackground,
  }) {
    return CustomButtonTheme(
      primaryBackground: primaryBackground ?? this.primaryBackground,
      primaryText: primaryText ?? this.primaryText,
      primaryDisabledBackground:
          primaryDisabledBackground ?? this.primaryDisabledBackground,
      errorBackground: errorBackground ?? this.errorBackground,
      errorText: errorText ?? this.errorText,
      errorDisabledBackground:
          errorDisabledBackground ?? this.errorDisabledBackground,
    );
  }

  @override
  CustomButtonTheme lerp(ThemeExtension<CustomButtonTheme>? other, double t) {
    if (other is! CustomButtonTheme) {
      return this;
    }
    return CustomButtonTheme(
      primaryBackground:
          Color.lerp(primaryBackground, other.primaryBackground, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      primaryDisabledBackground: Color.lerp(
        primaryDisabledBackground,
        other.primaryDisabledBackground,
        t,
      )!,
      errorBackground: Color.lerp(errorBackground, other.errorBackground, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      errorDisabledBackground: Color.lerp(
        errorDisabledBackground,
        other.errorDisabledBackground,
        t,
      )!,
    );
  }
}
