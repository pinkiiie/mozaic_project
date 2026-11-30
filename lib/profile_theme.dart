import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Profile themes: three background glows and one accent color.
class ProfileTheme {
  const ProfileTheme(this.id, this.name, this.glows, this.accent);

  final String id;
  final String name;
  final List<Color> glows;
  final Color accent;
}

const profileThemes = <ProfileTheme>[
  ProfileTheme('lavender', 'Lavender Dream',
      [MozaicColors.violet, MozaicColors.orchid, MozaicColors.mint], MozaicColors.lavender),
  ProfileTheme('mint', 'Mint Fresh',
      [MozaicColors.mint, MozaicColors.violet, MozaicColors.lavender], MozaicColors.mint),
  ProfileTheme('orchid', 'Orchid Night',
      [MozaicColors.orchid, MozaicColors.violet, MozaicColors.lavender], MozaicColors.orchid),
  ProfileTheme('cream', 'Cream Soda',
      [MozaicColors.cream, MozaicColors.orchid, MozaicColors.mint], MozaicColors.cream),
  ProfileTheme('violet', 'Violet Pulse',
      [MozaicColors.violet, MozaicColors.violet, MozaicColors.orchid], MozaicColors.violet),
];

ProfileTheme themeById(String id) {
  return profileThemes.firstWhere((t) => t.id == id, orElse: () => profileThemes.first);
}

/// All profile blocks users can show, hide and reorder.
const blockLabels = <String, String>{
  'about': 'About me',
  'mosaic': 'My mosaic',
  'interests': 'Interests',
  'favorites': 'Favorites',
  'quote': 'Quote',
};
