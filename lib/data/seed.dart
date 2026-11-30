import '../quiz/personality.dart';
import 'models.dart';
import 'music_catalog.dart';

class SeedData {
  final List<Profile> profiles = [];
  final List<Post> posts = [];
  final List<Connection> connections = [];
  final List<Message> messages = [];
  final Map<String, String> chatThemes = {};
}

int _ago(int hours, [int minutes = 0]) =>
    DateTime.now().subtract(Duration(hours: hours, minutes: minutes)).millisecondsSinceEpoch;

Map<Trait, int> _s(int o, int c, int e, int a, int st) => {
      Trait.openness: o,
      Trait.conscientiousness: c,
      Trait.extraversion: e,
      Trait.agreeableness: a,
      Trait.stability: st,
    };

MusicTrack _t(String id) => trackById(id) ?? musicCatalog.first;

/// 12 richly styled, distinct Y2K / MySpace x Instagram personas + visual feed + DMs.
SeedData buildSeed() {
  final s = SeedData();

  // 1. DEMO VISITOR — Nova (ready-made customizable Y2K flagship profile!)
  s.profiles.add(Profile(
    id: 'demo',
    username: 'nova.exe',
    displayName: 'Nova',
    pronouns: 'she/they',
    city: 'Bucharest',
    bio: 'Collecting iridescent CDs, late-night diner fries, and weird little websites from 2002. Tap Customize to tear this whole page apart.',
    statusLine: 'burning a fresh mixtape for Friday night',
    badge: 'chrome archivist',
    avatarMediaId: 'photo_chrome_fit',
    interests: ['Synth Pop', 'Digicams', 'Y2K Design', 'Vinyl', 'Night Drives'],
    scores: _s(6, 2, 4, 2, 1),
    typeName: 'The Spark',
    style: ProfileStyle(
      paletteColors: [0xFFB39EF7, 0xFF96FEE2, 0xFFD574F1, 0xFF726AFF, 0xFF8BE8FF],
      bgPattern: 'stars',
      cardStyle: 'chrome',
      displayFont: 'audiowide',
      bodyFont: 'plusJakarta',
      cornerRadius: 22,
      cardOpacity: 0.14,
      headerLayout: 'banner',
      avatarShape: 'starRing',
      coverMediaId: 'photo_minidisc',
      marqueeText: '✦ WELCOME TO NOVA.EXE ✦ SPIN THE PLAYLIST BELOW ✦ SIGN MY GUESTBOOK WALL ✦',
      pinnedStickers: ['on_repeat', 'main_char'],
    ),
    playlistTitle: '3AM Chrome Rotation',
    playlist: [_t('mag_image'), _t('daft_digital_love'), _t('grimes_oblivion')],
    topFriends: ['aria_lune', 'kai_chrome', 'nico_pixel', 'mira_dreams'],
    vibeNote: VibeNote(
      text: 'Imaginal Disk on loop all week',
      mood: '✦',
      trackId: 'mag_image',
      updatedAt: _ago(0, 22),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'demo_anthem', type: 'anthem', title: '3AM Chrome Rotation'),
      ProfileBlock(id: 'demo_about', type: 'about', title: 'Manifesto'),
      ProfileBlock(id: 'demo_top', type: 'top_friends', title: 'Top 4 Orbit'),
      ProfileBlock(
        id: 'demo_scrap',
        type: 'scrapbook',
        title: 'Polaroid Scrapbook',
        data: {
          'layout': 'polaroid',
          'mediaIds': ['photo_minidisc', 'photo_digicam_matcha', 'photo_night_rain', 'art:orbit_prism'],
          'caption': 'shot on a 2004 silver PowerShot + 35mm scans',
        },
      ),
      ProfileBlock(
        id: 'demo_obs',
        type: 'obsessions',
        title: 'Currently Into',
        data: {
          'items': [
            {'label': 'Listening', 'value': 'Magdalena Bay — Imaginal Disk'},
            {'label': 'Watching', 'value': 'Fallen Angels (1995) for the 4th time'},
            {'label': 'Hunting', 'value': 'A working translucent purple Game Boy'},
            {'label': 'Drinking', 'value': 'Oat iced matcha with way too much ice'},
          ],
        },
      ),
      ProfileBlock(
        id: 'demo_poll',
        type: 'poll',
        title: 'Help Me Pick',
        data: {
          'question': 'Next weekend side quest?',
          'options': ['Flea market digicam hunt', 'Rooftop synth listening session', '2am neon photo walk'],
          'votes': {'aria_lune': 1, 'kai_chrome': 0, 'sasha_35mm': 2, 'radu_mod': 1},
        },
      ),
      ProfileBlock(id: 'demo_mosaic', type: 'mosaic', title: 'My Mosaic'),
      ProfileBlock(id: 'demo_interests', type: 'interests', title: 'Tags'),
      ProfileBlock(
        id: 'demo_links',
        type: 'links',
        title: 'Elsewhere',
        data: {
          'links': [
            {'label': 'Spotify Playlists', 'url': 'open.spotify.com/user/nova_exe'},
            {'label': 'Letterboxd', 'url': 'letterboxd.com/nova_exe'},
            {'label': 'Are.na Moodboards', 'url': 'are.na/nova-chrome'},
          ],
        },
      ),
      ProfileBlock(id: 'demo_wall', type: 'guestbook', title: 'Sign My Wall'),
    ],
    guestbook: [
      GuestbookEntry(
        id: 'gb_d1',
        authorId: 'aria_lune',
        body: 'Your MiniDisc shelf is officially a museum piece. Bringing two blank MDs next time I am in Bucharest!',
        stickerId: 'on_repeat',
        createdAt: _ago(3),
      ),
      GuestbookEntry(
        id: 'gb_d2',
        authorId: 'kai_chrome',
        body: 'That metallic silver jacket belongs in a 2001 music video. Top 4 spot honored.',
        stickerId: 'approved',
        createdAt: _ago(11),
      ),
    ],
  ));

  // 2. ARIA — MiniDisc Archivist & Late-Night Synth DJ (Y2K OS Window + Electric Ice Cyan)
  s.profiles.add(Profile(
    id: 'aria_lune',
    username: 'aria.md80',
    displayName: 'Aria',
    pronouns: 'she/her',
    city: 'Cluj-Napoca',
    bio: 'Recording 2-hour bedroom French house sets onto Sony MD-80 discs. If your headphones are wireless I am politely judging you.',
    statusLine: 'labeling cassettes with silver sharpie',
    badge: 'md-80 dj',
    avatarMediaId: 'photo_minidisc',
    interests: ['French House', 'MiniDiscs', 'Vinyl', 'Club Posters', 'Synth Pop'],
    scores: _s(6, 1, 5, 2, 1),
    typeName: 'The Spark',
    style: ProfileStyle(
      paletteColors: [0xFF4CE0FF, 0xFF726AFF, 0xFF96FEE2, 0xFFD574F1],
      bgPattern: 'grid',
      cardStyle: 'window',
      displayFont: 'orbitron',
      bodyFont: 'spaceMono',
      cornerRadius: 10,
      cardOpacity: 0.16,
      headerLayout: 'banner',
      avatarShape: 'squircle',
      coverMediaId: 'photo_minidisc',
      marqueeText: 'NOW BROADCASTING FROM DECK_01 // WIRED HEADPHONES ONLY // SONY MD-80 ARCHIVE',
      pinnedStickers: ['on_repeat', 'late_night'],
    ),
    playlistTitle: 'MD-80 Bedroom Mix',
    playlist: [_t('daft_digital_love'), _t('justice_dance'), _t('crystal_vanished')],
    topFriends: ['demo', 'radu_mod', 'vlad_club', 'kai_chrome'],
    vibeNote: VibeNote(
      text: 'Found 3 sealed Sony MD-80s!!',
      mood: '♪',
      trackId: 'daft_digital_love',
      updatedAt: _ago(0, 45),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'a_anthem', type: 'anthem', title: 'DECK_01 // PLAYLIST'),
      ProfileBlock(id: 'a_about', type: 'about', title: 'README.TXT'),
      ProfileBlock(
        id: 'a_note',
        type: 'custom_note',
        title: 'Crate Digging Rules',
        data: {
          'text': '1. Always buy the record with the weird chrome sleeve.\n2. Never skip track 04.\n3. Wired Sony MDR headphones stay on during the train ride.',
        },
      ),
      ProfileBlock(
        id: 'a_scrap',
        type: 'scrapbook',
        title: 'Audio Hardware',
        data: {
          'layout': 'filmstrip',
          'mediaIds': ['photo_minidisc', 'photo_synth_desk', 'art:minidisc_wave'],
          'caption': 'current desk setup + favorite mixtapes',
        },
      ),
      ProfileBlock(id: 'a_top', type: 'top_friends', title: 'Top 4'),
      ProfileBlock(id: 'a_wall', type: 'guestbook', title: 'Guestbook'),
    ],
    guestbook: [
      GuestbookEntry(
        id: 'gb_a1',
        authorId: 'radu_mod',
        body: 'Still owe you that synth stem pack from Tuesday!',
        stickerId: 'late_night',
        createdAt: _ago(6),
      ),
    ],
  ));

  // 3. KAI — Cyber-Y2K Archive Stylist (Acid Lime + Liquid Silver + Sharp Cyber + Syne)
  s.profiles.add(Profile(
    id: 'kai_chrome',
    username: 'kai.00s',
    displayName: 'Kai',
    pronouns: 'they/them',
    city: 'Bucharest',
    bio: 'Archive stylist & thrifter hunting 1999 Oakley silhouettes, liquid silver windbreakers, and frosted acrylic everything.',
    statusLine: 'steaming a metallic trench for tomorrow\'s shoot',
    badge: 'archive stylist',
    avatarMediaId: 'photo_chrome_fit',
    interests: ['Archive Fashion', 'Hyperpop', 'Styling', 'Editorial', 'Chrome'],
    scores: _s(4, 5, 5, 1, 2),
    typeName: 'The Curator',
    style: ProfileStyle(
      paletteColors: [0xFFC8FF47, 0xFF8BE8FF, 0xFFE683F5, 0xFFFFFFFF],
      bgPattern: 'dots',
      cardStyle: 'cyber',
      displayFont: 'syne',
      bodyFont: 'dmSans',
      cornerRadius: 6,
      cardOpacity: 0.14,
      headerLayout: 'editorial',
      avatarShape: 'hex',
      coverMediaId: 'photo_chrome_fit',
      marqueeText: 'ARCHIVE 04 // LIQUID SILVER & OAKLEY 1999 // DM FOR STYLING PULLS',
      pinnedStickers: ['main_char', 'approved'],
    ),
    playlistTitle: 'Runway Chrome Mix',
    playlist: [_t('charli_sympathy'), _t('sophie_immaterial'), _t('pink_boy')],
    topFriends: ['demo', 'zoe_matcha', 'aria_lune', 'dara_velvet'],
    vibeNote: VibeNote(
      text: 'Metallic outerwear season never ends',
      mood: '⚡',
      trackId: 'charli_sympathy',
      updatedAt: _ago(1, 10),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'k_anthem', type: 'anthem', title: 'Runway Playlist'),
      ProfileBlock(id: 'k_about', type: 'about', title: 'Index'),
      ProfileBlock(
        id: 'k_scrap',
        type: 'scrapbook',
        title: 'Lookbook 04',
        data: {
          'layout': 'polaroid',
          'mediaIds': ['photo_chrome_fit', 'photo_glass_atrium', 'art:pearl_holo'],
          'caption': 'frosted glass + silver nylon test frames',
        },
      ),
      ProfileBlock(
        id: 'k_links',
        type: 'links',
        title: 'Archive Links',
        data: {
          'links': [
            {'label': 'Depop Rack', 'url': 'depop.com/kai00s'},
            {'label': 'Lookbook PDF', 'url': 'kai00s.studio/issue-04'},
          ],
        },
      ),
      ProfileBlock(id: 'k_wall', type: 'guestbook', title: 'Leave A Tag'),
    ],
    guestbook: [
      GuestbookEntry(
        id: 'gb_k1',
        authorId: 'zoe_matcha',
        body: 'Bringing my silver PowerShot to shoot lookbook 05!!',
        stickerId: 'main_char',
        createdAt: _ago(8),
      ),
    ],
  ));

  // 4. NICO — Indie Game Dev & CRT Shader Tinkerer (Phosphor Mint + Silkscreen + Scanlines)
  s.profiles.add(Profile(
    id: 'nico_pixel',
    username: 'nico.crt',
    displayName: 'Nico',
    pronouns: 'he/him',
    city: 'Timișoara',
    bio: 'Writing low-poly PS1 water shaders at 2am while Aphex Twin hums in the background. Zero unfinished side projects (lie).',
    statusLine: 'debugging a chromatic aberration pass',
    badge: 'crt coder',
    avatarMediaId: 'art:crt_pulse',
    interests: ['PS1 Graphics', 'Shaders', 'Ambient Techno', 'Retro Consoles', 'Pixel Art'],
    scores: _s(5, 5, 2, 1, 2),
    typeName: 'The Maker',
    style: ProfileStyle(
      paletteColors: [0xFF66FFCC, 0xFF2E8BFF, 0xFFC8FF47, 0xFF726AFF],
      bgPattern: 'scanlines',
      cardStyle: 'window',
      displayFont: 'silkscreen',
      bodyFont: 'jetbrains',
      cornerRadius: 8,
      cardOpacity: 0.18,
      headerLayout: 'editorial',
      avatarShape: 'squircle',
      coverMediaId: 'photo_synth_desk',
      marqueeText: '60FPS PS1 WATER SHADERS // SONY TRINITRON PVM // ZERO SLEEP MODE',
      pinnedStickers: ['late_night'],
    ),
    playlistTitle: 'CRT Compile BGM',
    playlist: [_t('aphex_xtal'), _t('m83_midnight'), _t('daft_digital_love')],
    topFriends: ['radu_mod', 'demo', 'teo_loop', 'elena_arch'],
    vibeNote: VibeNote(
      text: 'new CRT shader finally hits 60fps',
      mood: '▣',
      trackId: 'aphex_xtal',
      updatedAt: _ago(2),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'n_anthem', type: 'anthem', title: 'BGM.WAV'),
      ProfileBlock(id: 'n_about', type: 'about', title: 'SYS_INFO'),
      ProfileBlock(
        id: 'n_poll',
        type: 'poll',
        title: 'Console Debate',
        data: {
          'question': 'Greatest industrial design of the Y2K era?',
          'options': ['Sega Dreamcast', 'Translucent Purple Game Boy', 'Sony MiniDisc Walkman'],
          'votes': {'aria_lune': 2, 'demo': 1, 'teo_loop': 0},
        },
      ),
      ProfileBlock(
        id: 'n_obs',
        type: 'obsessions',
        title: 'Devlog Stack',
        data: {
          'items': [
            {'label': 'Building', 'value': 'Dreamcast-era skating prototype'},
            {'label': 'Monitor', 'value': 'Sony Trinitron PVM-14M2E'},
            {'label': 'Fuel', 'value': 'Double espresso + sour gummies'},
          ],
        },
      ),
      ProfileBlock(id: 'n_wall', type: 'guestbook', title: 'TERMINAL LOG'),
    ],
  ));

  // 5. MIRA — Risograph Zine Publisher & Dream-Pop Collage Artist (Playfair + Orchid)
  s.profiles.add(Profile(
    id: 'mira_dreams',
    username: 'mira.zine',
    displayName: 'Mira',
    pronouns: 'she/her',
    city: 'Iași',
    bio: 'Printing 50-copy lavender risograph poetry zines & trading mix CDs by snail mail. Make something small and call it a universe.',
    statusLine: 'folding zine issue #09 on the floor',
    badge: 'zinester',
    avatarMediaId: 'art:pearl_holo',
    interests: ['Risograph', 'Dream Pop', 'Poetry', 'Collage', '35mm Film'],
    scores: _s(6, 1, 2, 5, 1),
    typeName: 'The Dreamweaver',
    style: ProfileStyle(
      paletteColors: [0xFFE683F5, 0xFFFFB4D9, 0xFFB39EF7, 0xFFF1FCD4],
      bgPattern: 'aurora',
      cardStyle: 'chrome',
      displayFont: 'playfair',
      bodyFont: 'lora',
      cornerRadius: 26,
      cardOpacity: 0.14,
      headerLayout: 'centered',
      avatarShape: 'starRing',
      coverMediaId: 'photo_glass_atrium',
      marqueeText: '❀ ISSUE #09 LAVENDER RISOGRAPH ZINE OUT NOW ❀ TRADE MIX CDS BY MAIL ❀',
      pinnedStickers: ['dreamcore', 'approved'],
    ),
    playlistTitle: 'Dream Zine Side A',
    playlist: [_t('beach_space_song'), _t('cocteau_heaven'), _t('clairo_sexy')],
    topFriends: ['demo', 'sasha_35mm', 'dara_velvet', 'elena_arch'],
    vibeNote: VibeNote(
      text: 'Issue #09 smells like fresh ink',
      mood: '❀',
      trackId: 'beach_space_song',
      updatedAt: _ago(2, 30),
    ),
    isOnline: false,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'm_anthem', type: 'anthem', title: 'Soundtrack'),
      ProfileBlock(
        id: 'm_quote',
        type: 'quote',
        title: 'Margin Note',
        data: {'quote': 'Make something small, staple the spine, and mail it to a stranger.'},
      ),
      ProfileBlock(id: 'm_about', type: 'about', title: 'Dear Reader'),
      ProfileBlock(id: 'm_mosaic', type: 'mosaic', title: 'Color Study'),
      ProfileBlock(id: 'm_wall', type: 'guestbook', title: 'Guestbook'),
    ],
  ));

  // 6. ZOE — Digicam Collector & Matcha Archivist (Sticker Pop + Mint/Blush + Chakra Petch)
  s.profiles.add(Profile(
    id: 'zoe_matcha',
    username: 'zoe.digicam',
    displayName: 'Zoe',
    pronouns: 'she/her',
    city: 'Cluj-Napoca',
    bio: 'Documenting ordinary afternoons on a 4-megapixel 2005 Canon PowerShot with a pearl star charm. Always hunting the crispiest iced matcha.',
    statusLine: 'importing 84 flash photos from last night',
    badge: 'digicam club',
    avatarMediaId: 'photo_digicam_matcha',
    interests: ['Digicams', 'Matcha', 'Scrapbooking', 'UK Garage', 'Cafés'],
    scores: _s(2, 2, 2, 6, 5),
    typeName: 'The Haven',
    style: ProfileStyle(
      accentColor: 0xFF7BE8C4,
      secondaryColor: 0xFFFFA8D5,
      bgPattern: 'stars',
      cardStyle: 'sticker',
      displayFont: 'chakra',
      bodyFont: 'plusJakarta',
      cornerRadius: 24,
      cardOpacity: 0.16,
      headerLayout: 'banner',
      avatarShape: 'circle',
      coverMediaId: 'photo_digicam_matcha',
    ),
    anthem: _t('pink_boys_liar'),
    topFriends: ['kai_chrome', 'aria_lune', 'demo', 'elena_arch'],
    vibeNote: VibeNote(
      text: 'best iced matcha in Cluj found!',
      mood: '★',
      trackId: 'pink_boys_liar',
      updatedAt: _ago(1, 5),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'z_anthem', type: 'anthem', title: 'On My iPod'),
      ProfileBlock(id: 'z_about', type: 'about', title: 'Hi!!'),
      ProfileBlock(
        id: 'z_scrap',
        type: 'scrapbook',
        title: 'PowerShot Roll',
        data: {
          'mediaIds': ['photo_digicam_matcha', 'photo_glass_atrium'],
          'caption': 'direct from the SD card, zero editing',
        },
      ),
      ProfileBlock(id: 'z_interests', type: 'interests', title: 'Things I Love'),
      ProfileBlock(id: 'z_wall', type: 'guestbook', title: 'Sign Here'),
    ],
  ));

  // 7. RADU — Modular Synth Builder & Warehouse Producer (Ultraviolet + Magenta + Orbitron)
  s.profiles.add(Profile(
    id: 'radu_mod',
    username: 'radu.osc',
    displayName: 'Radu',
    pronouns: 'he/him',
    city: 'Bucharest',
    bio: 'Soldering DIY oscillators, patching glowing bedroom synths, and chasing basslines that rattle soda cans off the table.',
    statusLine: 'recording a 128bpm acid line',
    badge: 'synth builder',
    avatarMediaId: 'photo_synth_desk',
    interests: ['Modular Synth', 'PC Music', 'Live Sets', 'Audio DIY', 'Night Drives'],
    scores: _s(4, 2, 6, 1, 4),
    typeName: 'The Headliner',
    style: ProfileStyle(
      accentColor: 0xFFE846C4,
      secondaryColor: 0xFF726AFF,
      bgPattern: 'scanlines',
      cardStyle: 'cyber',
      displayFont: 'orbitron',
      bodyFont: 'jetbrains',
      cornerRadius: 12,
      cardOpacity: 0.16,
      headerLayout: 'banner',
      avatarShape: 'hex',
      coverMediaId: 'photo_synth_desk',
    ),
    anthem: _t('sophie_immaterial'),
    topFriends: ['demo', 'aria_lune', 'nico_pixel', 'vlad_club'],
    vibeNote: VibeNote(
      text: 'new patch sounds like liquid glass',
      mood: '〰',
      trackId: 'sophie_immaterial',
      updatedAt: _ago(0, 50),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'r_anthem', type: 'anthem', title: 'Patch Reference'),
      ProfileBlock(id: 'r_about', type: 'about', title: 'Signal Path'),
      ProfileBlock(
        id: 'r_scrap',
        type: 'scrapbook',
        title: 'Studio Glow',
        data: {
          'mediaIds': ['photo_synth_desk', 'art:crt_pulse'],
          'caption': 'midnight patch #41 — crystal waves',
        },
      ),
      ProfileBlock(id: 'r_wall', type: 'guestbook', title: 'Wall'),
    ],
  ));

  // 8. SASHA — Night-Train 35mm Photographer (Twilight Indigo + Warm Gold + Bricolage)
  s.profiles.add(Profile(
    id: 'sasha_35mm',
    username: 'sasha.grain',
    displayName: 'Sasha',
    pronouns: 'he/they',
    city: 'Brașov',
    bio: 'Pushing Cinestill 800T two stops in the rain. Always taking the slow sleeper train with a window seat and an MD player.',
    statusLine: 'waiting on lab scans from the rain walk',
    badge: '35mm night',
    avatarMediaId: 'photo_night_rain',
    interests: ['35mm Film', 'Night Trains', 'Jazz Hop', 'Architecture', 'Rain'],
    scores: _s(6, 2, 1, 2, 4),
    typeName: 'The Wanderer',
    style: ProfileStyle(
      accentColor: 0xFF7DE8FF,
      secondaryColor: 0xFFFFC57A,
      bgPattern: 'aurora',
      cardStyle: 'chrome',
      displayFont: 'bricolage',
      bodyFont: 'dmSans',
      cornerRadius: 18,
      cardOpacity: 0.14,
      headerLayout: 'banner',
      avatarShape: 'circle',
      coverMediaId: 'photo_night_rain',
    ),
    anthem: _t('nujabes_aruarian'),
    topFriends: ['mira_dreams', 'elena_arch', 'demo'],
    vibeNote: VibeNote(
      text: 'rain on wet asphalt = free cinema',
      mood: '☂',
      trackId: 'nujabes_aruarian',
      updatedAt: _ago(3),
    ),
    isOnline: false,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 's_anthem', type: 'anthem', title: 'Train Ride Track'),
      ProfileBlock(id: 's_about', type: 'about', title: 'Field Notes'),
      ProfileBlock(
        id: 's_scrap',
        type: 'scrapbook',
        title: 'Roll #118',
        data: {
          'mediaIds': ['photo_night_rain', 'photo_glass_atrium'],
          'caption': 'shot handheld at 1/30s after the downpour',
        },
      ),
      ProfileBlock(id: 's_wall', type: 'guestbook', title: 'Guestbook'),
    ],
  ));

  // 9. ELENA — Speculative Architecture & Frutiger Glass Optimist (Cerulean + Syne)
  s.profiles.add(Profile(
    id: 'elena_arch',
    username: 'elena.atrium',
    displayName: 'Elena',
    pronouns: 'she/her',
    city: 'Sibiu',
    bio: 'Architecture student mourning the chrome-and-glass futurism we were promised in 1999. Designing sunlit spiral staircases and water pavilions.',
    statusLine: 'sketching curved glass skylights',
    badge: 'frutiger arch',
    avatarMediaId: 'photo_glass_atrium',
    interests: ['Architecture', 'Frutiger Aero', 'Art Pop', 'Sketching', 'Museums'],
    scores: _s(2, 5, 1, 2, 5),
    typeName: 'The Anchor',
    style: ProfileStyle(
      accentColor: 0xFF66B2FF,
      secondaryColor: 0xFFE6F4FF,
      bgPattern: 'grid',
      cardStyle: 'chrome',
      displayFont: 'syne',
      bodyFont: 'plusJakarta',
      cornerRadius: 20,
      cardOpacity: 0.16,
      headerLayout: 'banner',
      avatarShape: 'starRing',
      coverMediaId: 'photo_glass_atrium',
    ),
    anthem: _t('imogen_headlock'),
    topFriends: ['sasha_35mm', 'mira_dreams', 'zoe_matcha'],
    vibeNote: VibeNote(
      text: 'blue hour inside a glass atrium hits diff',
      mood: '◈',
      trackId: 'imogen_headlock',
      updatedAt: _ago(4),
    ),
    isOnline: false,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'e_anthem', type: 'anthem', title: 'Studio Loop'),
      ProfileBlock(id: 'e_about', type: 'about', title: 'Blueprint'),
      ProfileBlock(id: 'e_mosaic', type: 'mosaic', title: 'Mosaic'),
      ProfileBlock(id: 'e_wall', type: 'guestbook', title: 'Visitor Log'),
    ],
  ));

  // 10. VLAD — DIY Listening-Party Host & Cassette Label (Cobalt + Sunset Tangerine)
  s.profiles.add(Profile(
    id: 'vlad_club',
    username: 'vlad.vinyl',
    displayName: 'Vlad',
    pronouns: 'he/him',
    city: 'Cluj-Napoca',
    bio: 'Hosting BYO-record living room listening sessions & running a tiny cassette micro-label. Bring one song that changed your brain chemistry.',
    statusLine: 'printing flyers for Saturday listening club',
    badge: 'tape label',
    avatarMediaId: 'art:sunset_chrome',
    interests: ['Listening Parties', 'House Music', 'Cassettes', 'Community', 'Vinyl'],
    scores: _s(2, 1, 5, 5, 2),
    typeName: 'The Connector',
    style: ProfileStyle(
      accentColor: 0xFFFF8866,
      secondaryColor: 0xFFFFD180,
      bgPattern: 'dots',
      cardStyle: 'window',
      displayFont: 'audiowide',
      bodyFont: 'nunito',
      cornerRadius: 16,
      cardOpacity: 0.14,
      headerLayout: 'centered',
      avatarShape: 'circle',
      coverMediaId: 'art:sunset_chrome',
    ),
    anthem: _t('kaytranada_10'),
    topFriends: ['aria_lune', 'radu_mod', 'zoe_matcha'],
    vibeNote: VibeNote(
      text: 'Saturday listening club theme vote is up!',
      mood: '♫',
      trackId: 'kaytranada_10',
      updatedAt: _ago(5),
    ),
    isOnline: true,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'v_anthem', type: 'anthem', title: 'Warm-Up Track'),
      ProfileBlock(id: 'v_about', type: 'about', title: 'Roll Call'),
      ProfileBlock(id: 'v_wall', type: 'guestbook', title: 'RSVP Wall'),
    ],
  ));

  // 11. DARA — Film Student & Midnight Playlist Architect (Plum + Champagne Cream)
  s.profiles.add(Profile(
    id: 'dara_velvet',
    username: 'dara.dream',
    displayName: 'Dara',
    pronouns: 'she/her',
    city: 'Bucharest',
    bio: 'Curating hyper-specific playlists like "walking home after a 2003 sci-fi screening" and logging everything on Letterboxd.',
    statusLine: 're-sequencing rainy-day playlist vol. 14',
    badge: 'cinephile',
    avatarMediaId: 'art:minidisc_wave',
    interests: ['Cinema', 'Alt R&B', 'Playlists', 'Thrifting', 'Design'],
    scores: _s(1, 5, 2, 5, 2),
    typeName: 'The Keeper',
    style: ProfileStyle(
      accentColor: 0xFFC59BFF,
      secondaryColor: 0xFFF1FCD4,
      bgPattern: 'aurora',
      cardStyle: 'chrome',
      displayFont: 'playfair',
      bodyFont: 'plusJakarta',
      cornerRadius: 24,
      cardOpacity: 0.14,
      headerLayout: 'centered',
      avatarShape: 'starRing',
      coverMediaId: 'art:minidisc_wave',
    ),
    anthem: _t('frank_nights'),
    topFriends: ['kai_chrome', 'mira_dreams', 'demo'],
    vibeNote: VibeNote(
      text: 'drop your top 4 Wong Kar-wai frames',
      mood: '✦',
      trackId: 'frank_nights',
      updatedAt: _ago(6),
    ),
    isOnline: false,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 'd_anthem', type: 'anthem', title: 'Credits Roll'),
      ProfileBlock(id: 'd_about', type: 'about', title: 'Director Notes'),
      ProfileBlock(
        id: 'd_obs',
        type: 'obsessions',
        title: 'Top 4 Films',
        data: {
          'items': [
            {'label': '01', 'value': 'Chunking Express (1994)'},
            {'label': '02', 'value': 'Paprika (2006)'},
            {'label': '03', 'value': 'Lost in Translation (2003)'},
            {'label': '04', 'value': 'Aftersun (2022)'},
          ],
        },
      ),
      ProfileBlock(id: 'd_wall', type: 'guestbook', title: 'Guestbook'),
    ],
  ));

  // 12. TEO — Jungle / Breakbeat Crate-Digger & Poster Designer (Press Start 2P + Electric Cyan)
  s.profiles.add(Profile(
    id: 'teo_loop',
    username: 'teo.breaks',
    displayName: 'Teo',
    pronouns: 'he/him',
    city: 'Timișoara',
    bio: 'Designing rave posters in 1998 QuarkXPress energy & chopping 160bpm breakbeats on an old sampler.',
    statusLine: 'rendering chrome 3D type for poster #22',
    badge: 'rave gfx',
    avatarMediaId: 'art:chrome_grid',
    interests: ['Graphic Design', 'Breakbeat', 'Y2K Type', 'Gaming', 'Posters'],
    scores: _s(5, 4, 3, 1, 2),
    typeName: 'The Maker',
    style: ProfileStyle(
      accentColor: 0xFF66E0FF,
      secondaryColor: 0xFFE8FF70,
      bgPattern: 'dots',
      cardStyle: 'sticker',
      displayFont: 'pressStart',
      bodyFont: 'spaceMono',
      cornerRadius: 6,
      cardOpacity: 0.16,
      headerLayout: 'editorial',
      avatarShape: 'squircle',
      coverMediaId: 'art:chrome_grid',
    ),
    anthem: _t('bladee_girls'),
    topFriends: ['nico_pixel', 'radu_mod', 'aria_lune'],
    isOnline: false,
    isSeed: true,
    customBlocks: [
      ProfileBlock(id: 't_anthem', type: 'anthem', title: '140BPM'),
      ProfileBlock(id: 't_about', type: 'about', title: 'INFO'),
      ProfileBlock(id: 't_wall', type: 'guestbook', title: 'SHOUTBOX'),
    ],
  ));

  // -------------------- RICH INSTAGRAM x MYSPACE FEED POSTS (ZERO REELS) --------------------

  void addPost({
    required String authorId,
    required String kind,
    required String body,
    required int hoursAgo,
    List<String> mediaIds = const [],
    MusicTrack? track,
    String location = '',
    String moodTag = '',
    String pollQuestion = '',
    List<String> pollOptions = const [],
    Map<String, int> pollVotes = const {},
    List<String> likes = const [],
    List<String> saves = const [],
    List<List<String>> comments = const [],
  }) {
    final id = 'seed_post_${s.posts.length}';
    final post = Post(
      id: id,
      authorId: authorId,
      body: body,
      createdAt: _ago(hoursAgo),
      kind: kind,
      mediaIds: List<String>.of(mediaIds),
      track: track,
      location: location,
      moodTag: moodTag,
      pollQuestion: pollQuestion,
      pollOptions: List<String>.of(pollOptions),
      pollVotes: Map<String, int>.of(pollVotes),
      likedBy: likes.toSet(),
      savedBy: saves.toSet(),
    );
    var n = 0;
    for (final c in comments) {
      post.comments.add(Comment(
        id: '${id}_c$n',
        authorId: c[0],
        body: c[1],
        createdAt: _ago(hoursAgo > 0 ? hoursAgo - 1 : 0, 12 * (n + 1)),
      ));
      n++;
    }
    s.posts.add(post);
  }

  addPost(
    authorId: 'aria_lune',
    kind: 'photo',
    body: 'Scored three sealed Sony MD-80 discs and a pair of vintage MDR-V700s at the flea market for almost nothing. Already burned a dream-pop cassette to match.',
    hoursAgo: 1,
    mediaIds: ['photo_minidisc', 'art:minidisc_wave'],
    track: _t('daft_digital_love'),
    location: 'Cluj-Napoca · Old Town',
    moodTag: 'crate digging',
    likes: ['demo', 'radu_mod', 'kai_chrome', 'vlad_club', 'nico_pixel'],
    saves: ['demo', 'radu_mod'],
    comments: [
      ['radu_mod', 'Wait MDR-V700s with intact earpads?? Actual museum find.'],
      ['demo', 'Save one MD-80 for my next mixtape swap please!!'],
    ],
  );

  addPost(
    authorId: 'kai_chrome',
    kind: 'photo',
    body: 'Liquid metallic nylon + translucent lilac lenses against frosted glass. Trying to bring back 2001 music-video optimism one coat at a time.',
    hoursAgo: 3,
    mediaIds: ['photo_chrome_fit', 'photo_glass_atrium'],
    track: _t('charli_sympathy'),
    location: 'Bucharest · Studio 04',
    moodTag: 'fit archive',
    likes: ['demo', 'zoe_matcha', 'dara_velvet', 'aria_lune'],
    saves: ['demo', 'zoe_matcha'],
    comments: [
      ['zoe_matcha', 'The lilac reflection on the frosted wall is unreal'],
      ['dara_velvet', 'Missy Elliott 2001 energy in the best possible way'],
    ],
  );

  addPost(
    authorId: 'radu_mod',
    kind: 'photo',
    body: '3am patch "Crystal Waves" on the frosted blue sequencer. Still obsessed with how an old CRT oscilloscope makes sound feel physical.',
    hoursAgo: 5,
    mediaIds: ['photo_synth_desk', 'art:crt_pulse'],
    track: _t('sophie_immaterial'),
    location: 'Bucharest · Bedroom Lab',
    moodTag: 'modular session',
    likes: ['aria_lune', 'nico_pixel', 'demo', 'teo_loop'],
    saves: ['nico_pixel'],
    comments: [
      ['nico_pixel', 'That CRT phosphor green glow is pure dopamine.'],
      ['aria_lune', 'Send the WAV so I can cut it onto MD tonight!'],
    ],
  );

  addPost(
    authorId: 'vlad_club',
    kind: 'poll',
    body: 'Saturday living-room listening party is locked in. Help me pick the strict vinyl + CD theme so everyone knows what to pack.',
    hoursAgo: 7,
    pollQuestion: 'Which theme for Listening Club #14?',
    pollOptions: [
      '2000–2005 French House & Electronic',
      'Dream Pop & Rainy Night Shoegaze',
      'Hyper-Glossy UK Garage & Alt R&B',
    ],
    pollVotes: {
      'aria_lune': 0,
      'radu_mod': 0,
      'mira_dreams': 1,
      'sasha_35mm': 1,
      'zoe_matcha': 2,
      'kai_chrome': 2,
    },
    location: 'Cluj-Napoca',
    moodTag: 'community poll',
    likes: ['aria_lune', 'zoe_matcha', 'demo'],
    comments: [
      ['zoe_matcha', 'Bring PinkPantheress + Kaytranada and I will bring matcha cookies'],
    ],
  );

  addPost(
    authorId: 'zoe_matcha',
    kind: 'photo',
    body: 'Found a brushed aluminum corner table with insane morning light. Silver PowerShot + iced matcha + holographic notebook = my whole personality.',
    hoursAgo: 10,
    mediaIds: ['photo_digicam_matcha', 'art:pearl_holo'],
    track: _t('pink_boys_liar'),
    location: 'Cluj-Napoca · Chrome Coffee',
    moodTag: 'digicam diary',
    likes: ['kai_chrome', 'elena_arch', 'mira_dreams', 'demo'],
    saves: ['demo', 'mira_dreams'],
    comments: [
      ['elena_arch', 'The aluminum tabletop reflection is peak light-mode aesthetic.'],
    ],
  );

  addPost(
    authorId: 'sasha_35mm',
    kind: 'photo',
    body: 'Walked four blocks in a sudden downpour just for these lavender and icy-cyan reflections on the wet asphalt. Zero edits, straight off the film scan.',
    hoursAgo: 14,
    mediaIds: ['photo_night_rain'],
    track: _t('nujabes_aruarian'),
    location: 'Brașov · Twilight Walk',
    moodTag: '35mm nocturnal',
    likes: ['mira_dreams', 'elena_arch', 'demo', 'dara_velvet', 'aria_lune'],
    saves: ['demo', 'dara_velvet'],
    comments: [
      ['mira_dreams', 'Looks like a still from a 1999 Wong Kar-wai sequel.'],
    ],
  );

  addPost(
    authorId: 'nico_pixel',
    kind: 'bulletin',
    body: 'Hot take: social apps peaked when you could spend 3 hours picking your profile font, background grid, and Top 4 friends instead of doomscrolling 15-second vertical videos.',
    hoursAgo: 17,
    moodTag: 'bulletin // hot take',
    likes: ['demo', 'aria_lune', 'kai_chrome', 'mira_dreams', 'teo_loop', 'radu_mod'],
    comments: [
      ['demo', '1000%. Give me custom hex colors and a profile anthem over endless reels any day.'],
      ['teo_loop', 'And bring back Guestbook walls so friends can actually leave art on your page.'],
    ],
  );

  addPost(
    authorId: 'elena_arch',
    kind: 'photo',
    body: 'Blue hour turning this curved glass & chrome atrium into a giant liquid pearl prism. Architecture used to dream about the future like this.',
    hoursAgo: 21,
    mediaIds: ['photo_glass_atrium', 'art:orbit_prism'],
    track: _t('imogen_headlock'),
    location: 'Sibiu · Glass Pavilion',
    moodTag: 'frutiger architecture',
    likes: ['sasha_35mm', 'zoe_matcha', 'demo', 'kai_chrome'],
    saves: ['elena_arch', 'demo'],
  );

  addPost(
    authorId: 'dara_velvet',
    kind: 'song',
    body: 'That exact moment at 3:30 in "Nights" when the beat flips and suddenly the whole evening feels cinematic. Drop your favorite beat-switch song below.',
    hoursAgo: 26,
    track: _t('frank_nights'),
    moodTag: 'song drop',
    likes: ['demo', 'kai_chrome', 'vlad_club', 'sasha_35mm'],
    comments: [
      ['radu_mod', 'Tame Impala — Let It Happen when the skipping CD loop breaks open.'],
      ['aria_lune', 'Magdalena Bay — Tunnel Vision outro!!'],
    ],
  );

  addPost(
    authorId: 'demo',
    kind: 'song',
    body: 'Just redesigned my Mozaic space with custom chrome stars, Audiowide typography, and Imaginal Disk spinning on my profile deck. Sign my guestbook if you stop by!',
    hoursAgo: 30,
    track: _t('mag_image'),
    location: 'Bucharest',
    moodTag: 'profile update',
    likes: ['aria_lune', 'kai_chrome', 'radu_mod', 'zoe_matcha'],
  );

  addPost(
    authorId: 'mira_dreams',
    kind: 'bulletin',
    body: 'Finished stapling 50 copies of Zine Issue #09 (orchid + icy blue soy ink). Trading copies for handwritten playlists, Polaroids, or burned CDs.',
    hoursAgo: 35,
    mediaIds: ['art:pearl_holo'],
    track: _t('beach_space_song'),
    location: 'Iași · Print Studio',
    moodTag: 'zine swap',
    likes: ['sasha_35mm', 'dara_velvet', 'zoe_matcha', 'demo'],
  );

  // -------------------- CONNECTIONS --------------------
  s.connections.addAll([
    Connection(a: 'demo', b: 'aria_lune', status: 'connected'),
    Connection(a: 'demo', b: 'kai_chrome', status: 'connected'),
    Connection(a: 'demo', b: 'radu_mod', status: 'connected'),
    Connection(a: 'demo', b: 'nico_pixel', status: 'connected'),
    Connection(a: 'zoe_matcha', b: 'demo', status: 'requested'),
    Connection(a: 'elena_arch', b: 'demo', status: 'requested'),
  ]);

  // -------------------- RICH PRE-SEEDED CHATS --------------------
  s.chatThemes['aria_lune'] = 'ice_prism';
  s.chatThemes['kai_chrome'] = 'vapor_orchid';
  s.chatThemes['radu_mod'] = 'cyber_mint';

  var m = 0;
  void msg(
    String from,
    String to,
    String body,
    int hours, {
    int mins = 0,
    String kind = 'text',
    String mediaRef = '',
    MusicTrack? track,
    int voiceSeconds = 0,
    String replyPreview = '',
    Map<String, String>? reactions,
    bool read = true,
  }) {
    s.messages.add(Message(
      id: 'seed_msg_${m++}',
      fromId: from,
      toId: to,
      body: body,
      createdAt: _ago(hours, mins),
      kind: kind,
      mediaRef: mediaRef,
      track: track,
      voiceSeconds: voiceSeconds,
      replyPreview: replyPreview,
      reactions: reactions,
      read: read,
    ));
  }

  // Aria chat (rich mix: text, track share, photo, sticker, unread message)
  msg('aria_lune', 'demo', 'Okay your new profile layout with the orbit stars is ridiculous (in the best way)', 20);
  msg('demo', 'aria_lune', 'Haha thank you!! Spent way too long tweaking the hex glow colors', 19,
      reactions: {'aria_lune': '❤️'});
  msg('aria_lune', 'demo', 'Put this on while you edit your scrapbook:', 18,
      kind: 'song', track: _t('daft_digital_love'), reactions: {'demo': '💿'});
  msg('aria_lune', 'demo', 'Sneak peek of the flea market haul before I posted it', 4,
      kind: 'photo', mediaRef: 'photo_minidisc', read: false);
  msg('aria_lune', 'demo', 'Come to Cluj for Listening Club #14 next weekend?!', 3, mins: 40, read: false);

  // Kai chat
  msg('kai_chrome', 'demo', 'Wait where did you find that holographic notebook from your scrapbook??', 12);
  msg('demo', 'kai_chrome', 'Tiny stationery shop near Universitate! I will grab you one tomorrow', 11,
      reactions: {'kai_chrome': '✨'});
  msg('kai_chrome', 'demo', 'You are officially an icon', 10, kind: 'sticker', mediaRef: 'approved');

  // Radu chat
  msg('radu_mod', 'demo', 'Sent you a quick synth loop idea from the 3am session', 16,
      kind: 'voice', voiceSeconds: 18);
  msg('demo', 'radu_mod', 'WHOA that arpeggio at 0:11 is pure chrome magic', 15,
      replyPreview: 'Voice note (18s)', reactions: {'radu_mod': '🔥'});
  msg('radu_mod', 'demo', 'Sending the full track link once I mix the kick', 6, read: false);

  // Nico chat
  msg('nico_pixel', 'demo', 'Testing the Y2K OS window frames on my profile—switched to Silkscreen font!', 28);
  msg('demo', 'nico_pixel', 'It literally looks like a 2001 Dreamcast web browser, 10/10', 27);

  return s;
}
