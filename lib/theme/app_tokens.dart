import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const paper = Color(0xFF071525);
  static const surface = Color(0xFF0D2236);
  static const surfaceElevated = Color(0xFF123750);
  static const accent = Color(0xFF36C2AE);
  static const accentPressed = Color(0xFF2AA896);
  static const ink = Color(0xFFF6F8FB);
  static const muted = Color(0xFFA9BBCA);
  static const line = Color(0xFF27455B);
  static const danger = Color(0xFFB42318);
  static const errorText = Color(0xFFFF9B8F);
  static const success = Color(0xFF22C55E);

  // 3.36:1 against #0D2236 surface (WCAG 1.4.11 non-text border).
  static const inputBorder = Color(0xFF4B7794);
  // 4.72:1 against #0D2236 surface (WCAG 1.4.11 error container border).
  static const errorBorder = Color(0xB8FF9B8F);

  static const atmosphereTop = Color(0xFF0C2338);
  static const atmosphereGlow = Color(0x52154656);
  static const surfaceRaised = Color(0xFF10283E);
  static const glassFill = Color(0xD610283E);
  static const glassDockFill = Color(0xE00B1F33);
  static const glassDrawerFill = Color(0xDB0B1F33);
  static const glassSolidFallback = Color(0xFF0E253A);
  static const glassActivePill = Color(0x2E36C2AE);
  // 4.01:1 against glassDockFill (WCAG 1.4.11 active indicator border).
  static const glassActiveBorder = Color(0xA636C2AE);
  static const glassEdgeTop = Color(0x38FFFFFF);
  static const glassEdgeTeal = Color(0x5936C2AE);
  static const glassEdgeBottom = Color(0x14FFFFFF);
  static const coverTop = Color(0xFF102B44);
  static const coverBottom = Color(0xFF091B2E);
  static const shadowColor = Color(0x66020810);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  // Keeps scrollable content clear of the floating Liquid Glass navigation dock.
  static const double dockClearance = 108;
  // Keeps bottom form CTAs clear of transient SnackBars on compact phones.
  static const double formBottomInset = 88;
}

abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 26;
  static const double pill = 999;
}

abstract final class AppLayout {
  static const double maxHomeWidth = 860;
  static const double maxDetailWidth = 720;
  static const double maxFormWidth = 560;
  static const double maxLoginWidth = 420;
  static const double maxDockWidth = 368;
  static const double borderWidth = 1;

  static double horizontalPadding(double viewportWidth) {
    if (viewportWidth >= 768) return AppSpacing.xl;
    if (viewportWidth < 360) return AppSpacing.md;
    return AppSpacing.base;
  }
}

abstract final class AppMotion {
  static const press = Duration(milliseconds: 120);
  static const component = Duration(milliseconds: 180);
  static const overlay = Duration(milliseconds: 240);
  static const curve = Curves.easeOutCubic;

  static Duration resolve(BuildContext context, Duration base) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
}

abstract final class AppIcons {
  static const IconData home = LucideIcons300.house;
  static const IconData projects = LucideIcons300.folderOpen;
  static const IconData certifications = LucideIcons300.award;
  static const IconData add = LucideIcons300.plus;
  static const IconData addProject = LucideIcons300.folderPlus;
  static const IconData addCertification = LucideIcons300.badgePlus;
  static const IconData profile = LucideIcons300.userRound;
  static const IconData signIn = LucideIcons300.logIn;
  static const IconData signOut = LucideIcons300.logOut;
  static const IconData menu = LucideIcons300.menu;
  static const IconData refresh = LucideIcons300.refreshCw;
  static const IconData arrowRight = LucideIcons300.arrowRight;
  static const IconData back = LucideIcons300.arrowLeft;
  static const IconData chevronRight = LucideIcons300.chevronRight;
  static const IconData date = LucideIcons300.calendarDays;
  static const IconData issueDate = LucideIcons300.calendarCheck;
  static const IconData expirationDate = LucideIcons300.calendarClock;
  static const IconData credentialId = LucideIcons300.fingerprint;
  static const IconData organization = LucideIcons300.building2;
  static const IconData link = LucideIcons300.link;
  static const IconData code = LucideIcons300.code;
  static const IconData lock = LucideIcons300.lock;
  static const IconData eye = LucideIcons300.eye;
  static const IconData eyeOff = LucideIcons300.eyeOff;
  static const IconData error = LucideIcons300.circleAlert;
  static const IconData success = LucideIcons300.circleCheck;
  static const IconData clear = LucideIcons300.x;
  static const IconData copy = LucideIcons300.copy;
  static const IconData check = LucideIcons300.check;
}
