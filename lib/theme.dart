import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Core brand colors sampled from the Mozaic iridescent chrome globe logo.
class MozaicColors {
  // Obsidian Dark Mode base
  static const ink = Color(0xFF060812);
  static const deepNavy = Color(0xFF0F1326);
  static const chromeDark = Color(0xFF1A1F38);

  // Iridescent Pearl Light Mode base
  static const pearl = Color(0xFFF3F5FC);
  static const silverMist = Color(0xFFE6EBF7);
  static const lightInk = Color(0xFF0D1022);
  static const lightSlate = Color(0xFF4B5272);

  // Signature holographic accents
  static const violet = Color(0xFF726AFF);
  static const violetDeep = Color(0xFF5347E8);
  static const lavender = Color(0xFFB39EF7);
  static const orchid = Color(0xFFD574F1);
  static const orchidDeep = Color(0xFFB034D6);
  static const mint = Color(0xFF96FEE2);
  static const mintDeep = Color(0xFF009982);
  static const iceCyan = Color(0xFF8BE8FF);
  static const cream = Color(0xFFF1FCD4);
  static const chromeSilver = Color(0xFFD8DFF2);

  /// Returns crisp high-contrast ink or white for text placed on top of [bg].
  static Color contrastOn(Color bg) {
    return bg.computeLuminance() > 0.42 ? ink : Colors.white;
  }

  /// Ensures an accent color remains legible as foreground text on the current theme.
  static Color readableAccent(Color c, {required bool isDark}) {
    final hsl = HSLColor.fromColor(c);
    if (isDark) {
      if (hsl.lightness < 0.62) {
        return hsl.withLightness(0.72).withSaturation((hsl.saturation + 0.1).clamp(0.0, 1.0)).toColor();
      }
      return c;
    } else {
      if (hsl.lightness > 0.45) {
        return hsl.withLightness(0.36).withSaturation((hsl.saturation + 0.12).clamp(0.0, 1.0)).toColor();
      }
      return c;
    }
  }
}

/// Semantic color tokens that adapt seamlessly between Y2K Obsidian Dark & Pearl Light.
class MozaicPalette {
  const MozaicPalette({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.accent,
    required this.secondary,
    required this.chromeShimmer,
    required this.navBg,
  });

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color textMuted;
  final Color textSubtle;
  final Color accent;
  final Color secondary;
  final List<Color> chromeShimmer;
  final Color navBg;

  static const dark = MozaicPalette(
    isDark: true,
    canvas: MozaicColors.ink,
    surface: Color(0x18FFFFFF),
    surfaceElevated: Color(0xFF14182D),
    border: Color(0x38C6D0F5),
    borderStrong: Color(0x88E4EAFF),
    text: Color(0xFFF6F8FF),
    textMuted: Color(0xB8DDE4FA),
    textSubtle: Color(0x80B7C1E3),
    accent: MozaicColors.lavender,
    secondary: MozaicColors.mint,
    chromeShimmer: [
      Color(0xFF9FB8FF),
      Color(0xFFF2F6FF),
      Color(0xFFD99BFF),
      Color(0xFF96FEE2),
    ],
    navBg: Color(0xE80A0D1C),
  );

  static const light = MozaicPalette(
    isDark: false,
    canvas: MozaicColors.pearl,
    surface: Color(0xCCFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0x558B97C2),
    borderStrong: Color(0xAA5347E8),
    text: MozaicColors.lightInk,
    textMuted: MozaicColors.lightSlate,
    textSubtle: Color(0xFF6B7394),
    accent: MozaicColors.violetDeep,
    secondary: MozaicColors.mintDeep,
    chromeShimmer: [
      Color(0xFF5347E8),
      Color(0xFF39A7DF),
      Color(0xFFB034D6),
      Color(0xFF009982),
    ],
    navBg: Color(0xEEFAFBFD),
  );

  static MozaicPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Curated Google Fonts for full MySpace-style profile typography freedom.
class FontChoice {
  const FontChoice(this.id, this.label, this.vibe);

  final String id;
  final String label;
  final String vibe;
}

class ProfileFonts {
  static const displayChoices = <FontChoice>[
    FontChoice('audiowide', 'Audiowide', 'Y2K Techno'),
    FontChoice('orbitron', 'Orbitron', 'Cyber Chrome'),
    FontChoice('syne', 'Syne', 'Avant-Garde'),
    FontChoice('chakra', 'Chakra Petch', 'Mecha Sans'),
    FontChoice('silkscreen', 'Silkscreen', 'Pixel OS'),
    FontChoice('bricolage', 'Bricolage', 'Neo-Grotesque'),
    FontChoice('playfair', 'Playfair', 'Editorial Serif'),
    FontChoice('pressStart', 'Press Start', 'Arcade 2000'),
  ];

  static const bodyChoices = <FontChoice>[
    FontChoice('plusJakarta', 'Plus Jakarta', 'Crisp Modern'),
    FontChoice('dmSans', 'DM Sans', 'Clean Studio'),
    FontChoice('spaceMono', 'Space Mono', 'Zine Mono'),
    FontChoice('jetbrains', 'JetBrains Mono', 'Terminal Tech'),
    FontChoice('nunito', 'Nunito', 'Soft Rounded'),
    FontChoice('lora', 'Lora', 'Diary Serif'),
  ];

  static TextStyle display(
    String id,
    double size, {
    Color? color,
    FontWeight? weight,
    double? height,
    double? letterSpacing,
  }) {
    final w = weight ?? FontWeight.w700;
    final h = height ?? 1.15;
    switch (id) {
      case 'orbitron':
        return GoogleFonts.orbitron(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          letterSpacing: letterSpacing ?? 0.6,
        );
      case 'syne':
        return GoogleFonts.syne(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w800,
          height: h,
          letterSpacing: letterSpacing ?? -0.2,
        );
      case 'chakra':
        return GoogleFonts.chakraPetch(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          letterSpacing: letterSpacing ?? 0.4,
        );
      case 'silkscreen':
        return GoogleFonts.silkscreen(
          fontSize: (size * 0.86).clamp(11, 36),
          color: color,
          height: h + 0.08,
          letterSpacing: letterSpacing ?? 0.2,
        );
      case 'bricolage':
        return GoogleFonts.bricolageGrotesque(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w800,
          height: h,
        );
      case 'playfair':
        return GoogleFonts.playfairDisplay(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w700,
          height: h,
        );
      case 'pressStart':
        return GoogleFonts.pressStart2p(
          fontSize: (size * 0.64).clamp(10, 24),
          color: color,
          height: h + 0.2,
        );
      case 'audiowide':
      default:
        return GoogleFonts.audiowide(
          fontSize: size,
          color: color,
          height: h,
          letterSpacing: letterSpacing ?? 0.3,
        );
    }
  }

  static TextStyle body(
    String id,
    double size, {
    Color? color,
    FontWeight? weight,
    double? height,
    FontStyle? fontStyle,
  }) {
    final w = weight ?? FontWeight.w500;
    final h = height ?? 1.45;
    switch (id) {
      case 'dmSans':
        return GoogleFonts.dmSans(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
      case 'spaceMono':
        return GoogleFonts.spaceMono(
          fontSize: (size * 0.92).clamp(11, 22),
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
      case 'jetbrains':
        return GoogleFonts.jetBrainsMono(
          fontSize: (size * 0.92).clamp(11, 22),
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
      case 'nunito':
        return GoogleFonts.nunito(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
      case 'lora':
        return GoogleFonts.lora(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
      case 'plusJakarta':
      default:
        return GoogleFonts.plusJakartaSans(
          fontSize: size,
          color: color,
          fontWeight: w,
          height: h,
          fontStyle: fontStyle,
        );
    }
  }

  static TextStyle mono(double size, {Color? color, FontWeight? weight}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      color: color,
      fontWeight: weight ?? FontWeight.w600,
    );
  }
}

class MozaicTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final textTheme = base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: MozaicPalette.dark.text,
      displayColor: MozaicPalette.dark.text,
    );
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MozaicColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: MozaicColors.lavender,
        onPrimary: MozaicColors.ink,
        secondary: MozaicColors.mint,
        onSecondary: MozaicColors.ink,
        surface: MozaicColors.deepNavy,
        onSurface: Color(0xFFF6F8FF),
      ),
      textTheme: textTheme,
      dividerColor: MozaicPalette.dark.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MozaicColors.chromeDark,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0x55B39EF7)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MozaicColors.deepNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x44C6D0F5)),
        ),
      ),
    );
  }

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final textTheme = base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: MozaicPalette.light.text,
      displayColor: MozaicPalette.light.text,
    );
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: MozaicColors.pearl,
      colorScheme: const ColorScheme.light(
        primary: MozaicColors.violetDeep,
        onPrimary: Colors.white,
        secondary: MozaicColors.mintDeep,
        onSecondary: Colors.white,
        surface: Colors.white,
        onSurface: MozaicColors.lightInk,
      ),
      textTheme: textTheme,
      dividerColor: MozaicPalette.light.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MozaicColors.lightInk,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x445347E8)),
        ),
      ),
    );
  }

  /// Default Mozaic Y2K chrome display style (adapts to light/dark if color omitted).
  static TextStyle display(
    double size, {
    Color? color,
    BuildContext? context,
  }) {
    final resolved = color ?? (context != null ? MozaicPalette.of(context).text : null);
    return GoogleFonts.audiowide(
      fontSize: size,
      color: resolved,
      height: 1.15,
      letterSpacing: 0.3,
    );
  }
}

/// Theme-aware chrome glass text field decoration.
InputDecoration mozaicField(
  BuildContext context,
  String label, {
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color? focusColor,
}) {
  final p = MozaicPalette.of(context);
  final active = focusColor ?? p.accent;
  OutlineInputBorder border(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    labelStyle: TextStyle(color: p.textMuted, fontWeight: FontWeight.w600),
    hintStyle: TextStyle(color: p.textSubtle),
    filled: true,
    fillColor: p.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.white.withValues(alpha: 0.85),
    border: border(p.border),
    enabledBorder: border(p.border),
    focusedBorder: border(active, 1.8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
  );
}
