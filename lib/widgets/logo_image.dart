import 'package:material_ui/material_ui.dart';

/// The three Mozaic logos, shown exactly as designed (never recolored or cropped).
/// Files live in assets/images/:
///   logo_full.png  = extended logo with the globe
///   logo_text.png  = text-only logo
///   app_icon.png   = app icon
class LogoImage extends StatelessWidget {
  const LogoImage.full({super.key, this.width = 320}) : asset = 'assets/images/logo_full.png';
  const LogoImage.text({super.key, this.width = 160}) : asset = 'assets/images/logo_text.png';
  const LogoImage.icon({super.key, this.width = 48}) : asset = 'assets/images/app_icon.png';

  final String asset;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      cacheWidth: (width * 2.5).round(),
      filterQuality: FilterQuality.medium,
    );
  }
}
