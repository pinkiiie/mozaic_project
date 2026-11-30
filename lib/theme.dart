import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors sampled from the Mozaic logo.
/// Dark text on every pastel passes the 4.5:1 contrast rule.
class MozaicColors {
  static const ink = Color(0xFF000305);
  static const violet = Color(0xFF726AFF);
  static const lavender = Color(0xFFB39EF7);
  static const orchid = Color(0xFFD574F1);
  static const mint = Color(0xFF96FEE2);
  static const cream = Color(0xFFF1FCD4);
}

class MozaicTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    );
    return base.copyWith(
      scaffoldBackgroundColor: MozaicColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: MozaicColors.lavender,
        secondary: MozaicColors.mint,
        surface: MozaicColors.ink,
      ),
      textTheme: textTheme,
    );
  }

  /// Techno display font (Y2K look). Use it for short titles only.
  static TextStyle display(double size, {Color color = Colors.white}) {
    return GoogleFonts.audiowide(fontSize: size, color: color, height: 1.15);
  }
}

/// Text field style that matches the glass look.
InputDecoration mozaicField(String label, {String? hint}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.08),
    border: border(Colors.white.withValues(alpha: 0.25)),
    enabledBorder: border(Colors.white.withValues(alpha: 0.25)),
    focusedBorder: border(MozaicColors.lavender, 2),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}
