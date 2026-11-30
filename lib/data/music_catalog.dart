import 'package:material_ui/material_ui.dart';

/// Represents a Spotify-linked or catalog song playable on profiles, posts, and chats.
class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.durationSec,
    required this.bpm,
    required this.colorValue,
    required this.accentValue,
    this.spotifyUrl = '',
    this.vibeNote = '',
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final int durationSec;
  final int bpm;
  final int colorValue;
  final int accentValue;
  final String spotifyUrl;
  final String vibeNote;
  final bool isCustom;

  Color get color => Color(colorValue);
  Color get accent => Color(accentValue);

  String get durationLabel {
    final m = durationSec ~/ 60;
    final s = (durationSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  MusicTrack copyWith({String? vibeNote, String? spotifyUrl}) => MusicTrack(
        id: id,
        title: title,
        artist: artist,
        album: album,
        genre: genre,
        durationSec: durationSec,
        bpm: bpm,
        colorValue: colorValue,
        accentValue: accentValue,
        spotifyUrl: spotifyUrl ?? this.spotifyUrl,
        vibeNote: vibeNote ?? this.vibeNote,
        isCustom: isCustom,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'genre': genre,
        'durationSec': durationSec,
        'bpm': bpm,
        'colorValue': colorValue,
        'accentValue': accentValue,
        'spotifyUrl': spotifyUrl,
        'vibeNote': vibeNote,
        'isCustom': isCustom,
      };

  factory MusicTrack.fromJson(Map<String, dynamic> j) => MusicTrack(
        id: (j['id'] as String?) ?? 'custom',
        title: (j['title'] as String?) ?? 'Untitled Track',
        artist: (j['artist'] as String?) ?? 'Unknown Artist',
        album: (j['album'] as String?) ?? 'Single',
        genre: (j['genre'] as String?) ?? 'Electronic',
        durationSec: (j['durationSec'] as num?)?.toInt() ?? 205,
        bpm: (j['bpm'] as num?)?.toInt() ?? 118,
        colorValue: (j['colorValue'] as num?)?.toInt() ?? 0xFF726AFF,
        accentValue: (j['accentValue'] as num?)?.toInt() ?? 0xFF96FEE2,
        spotifyUrl: (j['spotifyUrl'] as String?) ?? '',
        vibeNote: (j['vibeNote'] as String?) ?? '',
        isCustom: (j['isCustom'] as bool?) ?? false,
      );
}

/// Curated Spotify-style music catalog spanning Y2K electronic, dream-pop, alt-R&B, indie & synth.
const musicCatalog = <MusicTrack>[
  MusicTrack(
    id: 'mag_image',
    title: 'Image',
    artist: 'Magdalena Bay',
    album: 'Imaginal Disk',
    genre: 'Synth Pop',
    durationSec: 212,
    bpm: 122,
    colorValue: 0xFF5D54FF,
    accentValue: 0xFF8BE8FF,
    spotifyUrl: 'https://open.spotify.com/track/430qNtapCS3Q1eCs1r782b',
    vibeNote: 'holographic disc energy',
  ),
  MusicTrack(
    id: 'daft_digital_love',
    title: 'Digital Love',
    artist: 'Daft Punk',
    album: 'Discovery',
    genre: 'French House',
    durationSec: 301,
    bpm: 125,
    colorValue: 0xFF3E92FF,
    accentValue: 0xFFFF9DE2,
    spotifyUrl: 'https://open.spotify.com/track/2VEZx7NWsZ1D0eJ4uv5Fym',
    vibeNote: '2001 midnight chrome classic',
  ),
  MusicTrack(
    id: 'pink_boys_liar',
    title: "Boy's a liar",
    artist: 'PinkPantheress',
    album: 'Heaven knows',
    genre: 'UK Garage',
    durationSec: 131,
    bpm: 133,
    colorValue: 0xFFFF85C8,
    accentValue: 0xFF96FEE2,
    spotifyUrl: 'https://open.spotify.com/track/3AQrY2A5K4lH6R62H7X6a4',
    vibeNote: 'wired headphones on the bus',
  ),
  MusicTrack(
    id: 'beach_space_song',
    title: 'Space Song',
    artist: 'Beach House',
    album: 'Depression Cherry',
    genre: 'Dream Pop',
    durationSec: 320,
    bpm: 74,
    colorValue: 0xFFB854E8,
    accentValue: 0xFFF1C6FF,
    spotifyUrl: 'https://open.spotify.com/track/7H0ya83CMmgFcOhw0UB6ow',
    vibeNote: 'staring out a rain-streaked train window',
  ),
  MusicTrack(
    id: 'charli_sympathy',
    title: 'Sympathy is a knife',
    artist: 'Charli xcx',
    album: 'BRAT',
    genre: 'Hyperpop',
    durationSec: 151,
    bpm: 134,
    colorValue: 0xFFA4E820,
    accentValue: 0xFF171A12,
    spotifyUrl: 'https://open.spotify.com/track/5c9tBmJKbTdn1vhzXHeAwW',
    vibeNote: 'club strobe strobe strobe',
  ),
  MusicTrack(
    id: 'aphex_xtal',
    title: 'Xtal',
    artist: 'Aphex Twin',
    album: 'Selected Ambient Works 85-92',
    genre: 'Ambient Techno',
    durationSec: 294,
    bpm: 117,
    colorValue: 0xFF2AD4A8,
    accentValue: 0xFFA2FFE8,
    spotifyUrl: 'https://open.spotify.com/track/7o2AeQZsiCERsmtzWwq523',
    vibeNote: '3am CRT monitor hum',
  ),
  MusicTrack(
    id: 'nujabes_aruarian',
    title: 'Aruarian Dance',
    artist: 'Nujabes',
    album: 'Samurai Champloo',
    genre: 'Jazz Hop',
    durationSec: 250,
    bpm: 91,
    colorValue: 0xFF6A7FFF,
    accentValue: 0xFFFFD18A,
    spotifyUrl: 'https://open.spotify.com/track/6e66lH4C1h4Q6aH54sC5H4',
    vibeNote: 'late night walk through the city',
  ),
  MusicTrack(
    id: 'sophie_immaterial',
    title: 'Immaterial',
    artist: 'SOPHIE',
    album: 'OIL OF EVERY PEARL',
    genre: 'PC Music',
    durationSec: 232,
    bpm: 128,
    colorValue: 0xFFE846C4,
    accentValue: 0xFF8BE8FF,
    spotifyUrl: 'https://open.spotify.com/track/6GoLARmR2O6v4c7N5r46n4',
    vibeNote: 'liquid chrome euphoria',
  ),
  MusicTrack(
    id: 'imogen_headlock',
    title: 'Headlock',
    artist: 'Imogen Heap',
    album: 'Speak for Yourself',
    genre: 'Art Pop',
    durationSec: 216,
    bpm: 124,
    colorValue: 0xFF4CA8FF,
    accentValue: 0xFFE3F2FF,
    spotifyUrl: 'https://open.spotify.com/track/6H2oQ6K4f4M3sP8r3cV6m9',
    vibeNote: 'frutiger aero glass sky',
  ),
  MusicTrack(
    id: 'frank_nights',
    title: 'Nights',
    artist: 'Frank Ocean',
    album: 'Blonde',
    genre: 'Alt R&B',
    durationSec: 307,
    bpm: 90,
    colorValue: 0xFF8F6BFF,
    accentValue: 0xFFF1FCD4,
    spotifyUrl: 'https://open.spotify.com/track/7eqoqGkKwgOaWNNHx90uEZ',
    vibeNote: 'waiting for the beat switch',
  ),
  MusicTrack(
    id: 'kaytranada_10',
    title: '10%',
    artist: 'KAYTRANADA ft. Kali Uchis',
    album: 'BUBBA',
    genre: 'House / Groove',
    durationSec: 186,
    bpm: 108,
    colorValue: 0xFFFF7A59,
    accentValue: 0xFFFFD885,
    spotifyUrl: 'https://open.spotify.com/track/41SwdQIX8Hy2u6fuEDgvWr',
    vibeNote: 'rooftop golden hour',
  ),
  MusicTrack(
    id: 'bladee_girls',
    title: 'Girls Just Want to Have Fun',
    artist: 'Bladee & Ecco2k',
    album: 'Crest',
    genre: 'Cloud Pop',
    durationSec: 135,
    bpm: 140,
    colorValue: 0xFF66E0FF,
    accentValue: 0xFFE8FF70,
    spotifyUrl: 'https://open.spotify.com/track/2B4v8e0X3c5a6M3sP1y8B9',
    vibeNote: 'hyper-glossy nostalgia',
  ),
  MusicTrack(
    id: 'grimes_oblivion',
    title: 'Oblivion',
    artist: 'Grimes',
    album: 'Visions',
    genre: 'Synth Pop',
    durationSec: 251,
    bpm: 156,
    colorValue: 0xFFD574F1,
    accentValue: 0xFF96FEE2,
    spotifyUrl: 'https://open.spotify.com/track/3LGsgpx4TfxhXum07POs2q',
    vibeNote: 'neon roller rink energy',
  ),
  MusicTrack(
    id: 'tame_let_it_happen',
    title: 'Let It Happen',
    artist: 'Tame Impala',
    album: 'Currents',
    genre: 'Psych Synth',
    durationSec: 467,
    bpm: 125,
    colorValue: 0xFF9E5CF7,
    accentValue: 0xFFFF88B8,
    spotifyUrl: 'https://open.spotify.com/track/2X485T9Z5Ly0xyaghN73ed',
    vibeNote: 'chrome ball floating over water',
  ),
  MusicTrack(
    id: 'men_i_trust_show',
    title: 'Show Me How',
    artist: 'Men I Trust',
    album: 'Oncle Jazz',
    genre: 'Indie Dream',
    durationSec: 215,
    bpm: 84,
    colorValue: 0xFF62C8B8,
    accentValue: 0xFFF1FCD4,
    spotifyUrl: 'https://open.spotify.com/track/01TyFEZu6mHbffsVfxgrFn',
    vibeNote: 'warm bassline sunday',
  ),
  MusicTrack(
    id: 'caroline_island',
    title: 'Welcome to My Island',
    artist: 'Caroline Polachek',
    album: 'Desire, I Want to Turn Into You',
    genre: 'Art Pop',
    durationSec: 233,
    bpm: 112,
    colorValue: 0xFFFF6688,
    accentValue: 0xFF96FEE2,
    spotifyUrl: 'https://open.spotify.com/track/134y6L2t4v3c1D5S8n4G9A',
    vibeNote: 'main character montage',
  ),
  MusicTrack(
    id: 'bjork_pagan',
    title: 'Pagan Poetry',
    artist: 'Björk',
    album: 'Vespertine',
    genre: 'Microbeat',
    durationSec: 314,
    bpm: 87,
    colorValue: 0xFFAEC6FF,
    accentValue: 0xFFFFFFFF,
    spotifyUrl: 'https://open.spotify.com/track/43N1H3M5v7Q1p9s8W4A6K2',
    vibeNote: 'crystalline winter 2001',
  ),
  MusicTrack(
    id: 'flume_never',
    title: 'Never Be Like You',
    artist: 'Flume ft. Kai',
    album: 'Skin',
    genre: 'Future Bass',
    durationSec: 233,
    bpm: 120,
    colorValue: 0xFFC45BFF,
    accentValue: 0xFF7DE8FF,
    spotifyUrl: 'https://open.spotify.com/track/5AWO5a82e0b6A1b8Q9K3C1',
    vibeNote: 'shimmering synth chords',
  ),
];

MusicTrack? trackById(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final t in musicCatalog) {
    if (t.id == id) return t;
  }
  return null;
}

/// Builds a custom track from user input or a pasted Spotify share link.
MusicTrack buildCustomSpotifyTrack({
  required String title,
  required String artist,
  String spotifyUrl = '',
  String vibeNote = '',
  int? accentColor,
}) {
  final cleanTitle = title.trim().isEmpty ? 'Custom Track' : title.trim();
  final cleanArtist = artist.trim().isEmpty ? 'Spotify Pick' : artist.trim();
  final cleanUrl = spotifyUrl.trim();
  final hash = (cleanTitle.hashCode ^ cleanArtist.hashCode).abs();
  final baseColor = accentColor ??
      const [0xFF726AFF, 0xFFD574F1, 0xFF3E92FF, 0xFF00C2A8, 0xFFFF6B9D][hash % 5];

  return MusicTrack(
    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
    title: cleanTitle,
    artist: cleanArtist,
    album: cleanUrl.contains('spotify.com') ? 'Spotify Track' : 'Custom Mix',
    genre: 'User Pick',
    durationSec: 180 + (hash % 95),
    bpm: 100 + (hash % 36),
    colorValue: baseColor,
    accentValue: 0xFF96FEE2,
    spotifyUrl: cleanUrl,
    vibeNote: vibeNote.trim(),
    isCustom: true,
  );
}
