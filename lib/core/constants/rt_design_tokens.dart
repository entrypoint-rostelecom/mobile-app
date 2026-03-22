import 'package:flutter/material.dart';

abstract final class RTColors {
  static const Color purple = Color(0xFF7700FF);
  static const Color orange = Color(0xFFFF4F12);
  static const Color black = Color(0xFF101828);
  static const Color white = Color(0xFFFFFFFF);

  static const Color neutral50 = Color(0xFFF9FAFB);
  static const Color neutral100 = Color(0xFFF3F4F6);
  static const Color neutral200 = Color(0xFFE5E7EB);
  static const Color neutral300 = Color(0xFFD1D5DB);
  static const Color neutral400 = Color(0xFF9CA3AF);
  static const Color neutral500 = Color(0xFF6B7280);
  static const Color neutral600 = Color(0xFF4B5563);
  static const Color neutral700 = Color(0xFF374151);
  static const Color neutral800 = Color(0xFF1F2937);
  static const Color neutral900 = Color(0xFF111827);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF97316);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  static const Color controlPrimaryHover = Color(0xFF6B00E6);
  static const Color controlPrimaryActive = Color(0xFF5C00CC);
}

abstract final class RTSpace {
  static const double s0 = 0;
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s7 = 28;
  static const double s8 = 32;
  static const double s9 = 40;
  static const double s10 = 48;
  static const double s11 = 56;
  static const double s12 = 64;
}

abstract final class RTRadius {
  static const double none = 0;
  static const double xs = 2;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double sheet = 24;
  static const double pill = 999;
  static const double round = 9999;
}

abstract final class RTShadows {
  static const BoxShadow xs = BoxShadow(
    color: Color(0x0F101828),
    offset: Offset(0, 1),
    blurRadius: 2,
    spreadRadius: 0,
  );

  static const BoxShadow sm = BoxShadow(
    color: Color(0x1A101828),
    offset: Offset(0, 1),
    blurRadius: 3,
    spreadRadius: 0,
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x1F101828),
    offset: Offset(0, 4),
    blurRadius: 8,
    spreadRadius: -2,
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x29101828),
    offset: Offset(0, 10),
    blurRadius: 15,
    spreadRadius: -3,
  );

  static const BoxShadow xl = BoxShadow(
    color: Color(0x33101828),
    offset: Offset(0, 18),
    blurRadius: 25,
    spreadRadius: -5,
  );
}
