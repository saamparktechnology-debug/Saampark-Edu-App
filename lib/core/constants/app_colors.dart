import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Saampark Design System — Core Brand Palette
  static const Color navyPrimary = Color(0xFF173B7A);
  static const Color royalBlue = Color(0xFF2864D7);
  static const Color deepNavy = Color(0xFF0F2B5C);
  static const Color headerNavy = Color(0xFF173B7A);
  static const Color softBlueBg = Color(0xFFEAF1FF);

  // Light Theme Surfaces
  static const Color lightBackground = Color(0xFFF4F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInputFill = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF17243A);
  static const Color lightTextSecondary = Color(0xFF778397);
  static const Color lightNavBarBg = Color(0xFFFFFFFF);

  // Dark Theme Surfaces
  static const Color background = Color(0xFF0B1120);
  static const Color bgDeep = Color(0xFF070B14);
  static const Color bgTop = Color(0xFF13203D);
  static const Color surface = Color(0xFF151E34);
  static const Color surfaceLight = Color(0xFF1E2945);
  static const Color navBarBg = Color(0xFF11182B);

  // Brand Primary & Semantic Accents
  static const Color primary = navyPrimary;
  static const Color secondary = royalBlue;

  static const Color blue = Color(0xFF2864D7);
  static const Color green = Color(0xFF16A34A);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFDC2626);
  static const Color purple = Color(0xFF7C3AED);

  // Badges & Status Pills
  static const Color walletPillBg = Color(0xFF16A34A);
  static const Color referralPillBg = Color(0xFF7C3AED);
  static const Color verifiedGreen = Color(0xFF22C55E);
  static const Color liveSoonBlue = Color(0xFF2864D7);
  static const Color scheduledBg = Color(0xFFE2E8F0);
  static const Color scheduledText = Color(0xFF64748B);
  static const Color badgeRed = Color(0xFFEF4444);

  // Quick Access Icon Tile Backgrounds
  static const Color tileBlueBg = Color(0xFFE8F0FE);
  static const Color tileGreenBg = Color(0xFFE6F7EE);
  static const Color tileOrangeBg = Color(0xFFFEF3E2);
  static const Color tilePurpleBg = Color(0xFFF3E8FF);

  // Dark Mode Text & Border
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color border = Color(0xFF273554);

  // Compatibility Aliases (existing screens won't break)
  static const Color primaryPurple = navyPrimary;
  static const Color lightPurple = royalBlue;
  static const Color scaffoldBg = background;
  static const Color cardBg = surface;
  static const Color cardBorder = border;
  static const Color accentGreen = Color(0xFF16A34A);
  static const Color accentRed = Color(0xFFEF4444);

  // Theme-aware helpers
  static Color scaffold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? background
          : lightBackground;

  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? surface
          : lightSurface;

  static Color cardOutline(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? border : lightBorder;

  static Color titleText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? textPrimary
          : lightTextPrimary;

  static Color subText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? textSecondary
          : lightTextSecondary;

  // Gradients
  static const LinearGradient screenBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, background, bgDeep],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2864D7), Color(0xFF173B7A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF173B7A), Color(0xFF1E4B9E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient welcomeBannerGradient = LinearGradient(
    colors: [Color(0xFF2864D7), Color(0xFF173B7A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lavenderBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2864D7), Color(0xFF173B7A)],
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2864D7), Color(0xFF173B7A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF15803D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Study Resources 2x2 Grid Gradients
  static const LinearGradient resourcePurpleGradient = LinearGradient(
    colors: [Color(0xFFA855F7), Color(0xFF7E22CE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient resourceBlueGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient resourceGreenGradient = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF15803D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient resourceOrangeGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
