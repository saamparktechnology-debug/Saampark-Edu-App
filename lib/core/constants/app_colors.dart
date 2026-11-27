import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B0E24);
  static const Color bgDeep = Color(0xFF070919);
  static const Color bgTop = Color(0xFF141236);
  static const Color surface = Color(0xFF151936);
  static const Color surfaceLight = Color(0xFF1D2246);
  static const Color navBarBg = Color(0xFF121530);

  static const Color primary = Color(0xFF7B4DFF);
  static const Color secondary = Color(0xFFA78BFA);

  static const Color blue = Color(0xFF168CF5);
  static const Color green = Color(0xFF0FA968);
  static const Color orange = Color(0xFFEB7315);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A6C8);

  static const Color border = Color(0xFF2B315E);

  // Compatibility aliases used across existing screens/themes.
  static const Color primaryPurple = primary;
  static const Color lightPurple = secondary;
  static const Color scaffoldBg = background;
  static const Color cardBg = surface;
  static const Color cardBorder = border;
  static const Color accentGreen = Color(0xFF56F0B3);
  static const Color accentRed = Color(0xFFFF4D67);

  static const LinearGradient screenBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, background, bgDeep],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8E5BFF), Color(0xFF6332F8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lavenderBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDF0FF), Color(0xFFDCD8FF), Color(0xFFC6C2FF)],
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF1585D6), Color(0xFF0E3D85)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF0FA968), Color(0xFF0C523E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFEB7315), Color(0xFF9C370B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
