import 'models.dart';
import '../quiz/personality.dart';

class SeedData {
  final List<Profile> profiles = [];
  final List<Post> posts = [];
  final List<Connection> connections = [];
  final List<Message> messages = [];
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

/// Fictional people so the app feels alive from the first minute.
SeedData buildSeed() {
  final s = SeedData();

  Profile p(
    String id,
    String name,
    String city,
    String bio,
    List<String> interests,
    Map<Trait, int> scores,
    String type,
    String theme,
    List<String> blocks,
    List<String> favorites,
    String quote,
  ) {
    final profile = Profile(
      id: id,
      username: id,
      displayName: name,
      city: city,
      bio: bio,
      interests: interests,
      scores: scores,
      typeName: type,
      themeId: theme,
      blocks: blocks,
      favorites: favorites,
      quote: quote,
      isSeed: true,
    );
    s.profiles.add(profile);
    return profile;
  }

  p('demo', 'Demo Visitor', 'Bucharest', 'Exploring Mozaic and looking for people with a good vibe.',
      ['Music', 'Travel', 'Art'], _s(6, 2, 4, 2, 1), 'The Spark', 'lavender',
      ['about', 'favorites', 'mosaic', 'interests', 'quote'],
      ['Song: anything with a great bassline', 'Place: small record shops', 'Film: Lost in Translation'],
      'Say yes first, plan later.');
  p('aria_lune', 'Aria', 'Cluj-Napoca', 'Chasing new sounds and good company.',
      ['Music', 'Travel', 'Art'], _s(6, 1, 5, 2, 1), 'The Spark', 'violet',
      ['about', 'favorites', 'mosaic', 'interests'],
      ['Song: late-night synth pop', 'Place: Cluj old town', 'Book: poetry zines'], '');
  p('mira_dreams', 'Mira', 'Iași', 'Building little worlds out of words and colors.',
      ['Art', 'Books', 'Journaling'], _s(6, 1, 2, 5, 1), 'The Dreamweaver', 'orchid',
      ['quote', 'about', 'mosaic', 'interests'], ['Book: fairy tales for adults'],
      'Make something small and call it a universe.');
  p('leo_wander', 'Leo', 'Brașov', 'Slow trips, strong coffee, long walks.',
      ['Travel', 'Nature', 'Photography'], _s(6, 2, 1, 2, 4), 'The Wanderer', 'mint',
      ['about', 'mosaic', 'favorites', 'interests'],
      ['Place: mountain trains', 'Gear: one very old film camera'], '');
  p('nico_makes', 'Nico', 'Timișoara', 'If it is half-finished, I am on it.',
      ['Design', 'Art', 'Gaming'], _s(5, 5, 2, 1, 2), 'The Maker', 'violet',
      ['about', 'interests', 'mosaic'], [], '');
  p('dara_curates', 'Dara', 'Bucharest', 'Moodboards, playlists and one very good shelf.',
      ['Fashion', 'Design', 'Music'], _s(2, 5, 5, 1, 2), 'The Curator', 'cream',
      ['about', 'favorites', 'interests', 'mosaic'],
      ['Song: rainy day playlist, vol. 12', 'Store: the thrift shop near Unirii'], '');
  p('teo_keeps', 'Teo', 'Bucharest', 'The friend who remembers your birthday.',
      ['Cooking', 'Books', 'Film'], _s(1, 5, 2, 5, 2), 'The Keeper', 'lavender',
      ['about', 'interests', 'quote'], [], 'Good food is a love language.');
  p('ioana_calm', 'Ioana', 'Iași', 'Calm planner, cozy corners.',
      ['Journaling', 'Nature', 'Books'], _s(2, 5, 1, 2, 5), 'The Anchor', 'mint',
      ['about', 'mosaic', 'interests'], [], '');
  p('vlad_connects', 'Vlad', 'Cluj-Napoca', 'Always organizing the next meetup.',
      ['Music', 'Dance', 'Travel'], _s(2, 1, 5, 5, 2), 'The Connector', 'orchid',
      ['about', 'favorites', 'mosaic', 'interests'],
      ['Event: open-mic nights', 'Song: any singalong'], '');
  p('cami_spot', 'Cami', 'Bucharest', 'Stage lights are my natural habitat.',
      ['Dance', 'Fashion', 'Music'], _s(2, 2, 6, 1, 4), 'The Headliner', 'violet',
      ['quote', 'about', 'interests', 'mosaic'], [], 'If the room is quiet, bring the music.');
  p('sofi_haven', 'Sofi', 'Timișoara', 'Tea, plants and quiet kindness.',
      ['Nature', 'Cooking', 'Journaling'], _s(1, 2, 1, 6, 5), 'The Haven', 'cream',
      ['about', 'interests', 'mosaic'], [], '');
  p('radu_beats', 'Radu', 'Bucharest', 'Live music over everything.',
      ['Music', 'Gaming', 'Film'], _s(5, 2, 5, 1, 2), 'The Spark', 'violet',
      ['about', 'favorites', 'interests', 'mosaic'],
      ['Gig: small clubs, loud amps', 'Game: anything co-op'], '');
  p('elena_frames', 'Elena', 'Iași', 'Photographing small moments for people I love.',
      ['Photography', 'Art', 'Thrifting'], _s(5, 1, 2, 5, 2), 'The Dreamweaver', 'lavender',
      ['about', 'mosaic', 'interests'], [], '');

  void post(String authorId, String body, int hours,
      {List<String> likes = const [], List<List<String>> comments = const []}) {
    final id = 'seed_post_${s.posts.length}';
    final post = Post(
      id: id,
      authorId: authorId,
      body: body,
      createdAt: _ago(hours),
      likedBy: likes.toSet(),
    );
    var n = 0;
    for (final c in comments) {
      post.comments.add(Comment(
        id: '${id}_c$n',
        authorId: c[0],
        body: c[1],
        createdAt: _ago(hours > 0 ? hours - 1 : 0, 10 * (n + 1)),
      ));
      n++;
    }
    s.posts.add(post);
  }

  post('aria_lune', 'Found a tiny record shop today. Walked in for five minutes, left after an hour.', 2,
      likes: ['radu_beats', 'demo', 'vlad_connects'],
      comments: [
        ['radu_beats', 'Which one?! Send me the street name.'],
        ['demo', 'This is exactly my kind of afternoon.'],
      ]);
  post('mira_dreams', 'New moodboard: lavender skies, old film grain and handwritten notes.', 5,
      likes: ['elena_frames', 'sofi_haven']);
  post('leo_wander', 'The best part of any trip is the train ride before you arrive.', 9,
      likes: ['aria_lune'],
      comments: [['ioana_calm', 'Window seat, always.']]);
  post('nico_makes', 'Finished the poster series! Three weeks, two redesigns, zero regrets.', 14,
      likes: ['dara_curates', 'mira_dreams', 'demo']);
  post('dara_curates', 'Rebuilt my playlist for rainy days. Send me your favorite song for it.', 20,
      comments: [['aria_lune', 'Anything slow with a synth. Trust me.']]);
  post('demo', 'Just found my Personality Type. The Spark, apparently. Not surprised!', 24,
      likes: ['aria_lune', 'radu_beats']);
  post('teo_keeps', 'Cooked for six friends tonight. Nobody left hungry, that is the whole goal.', 26,
      likes: ['sofi_haven', 'ioana_calm']);
  post('ioana_calm', 'Sunday reset: planner open, tea ready, phone on silent.', 30,
      likes: ['sofi_haven']);
  post('vlad_connects', 'Who is up for a small open-mic meetup in Cluj next month?', 36,
      likes: ['aria_lune', 'cami_spot'],
      comments: [['aria_lune', 'Count me in!'], ['cami_spot', 'Only if I can sing last.']]);
  post('cami_spot', 'Dance class tonight was a mood. New choreo is coming!', 41,
      likes: ['vlad_connects']);
  post('sofi_haven', 'My balcony plants are finally blooming. Little wins matter.', 48,
      likes: ['mira_dreams', 'ioana_calm', 'teo_keeps']);
  post('radu_beats', 'Anyone else counting the days until the next festival season?', 55,
      likes: ['aria_lune', 'demo'],
      comments: [['demo', 'Already planning the outfits.']]);
  post('elena_frames', 'Golden hour in the old town. Some days the light does all the work.', 60,
      likes: ['leo_wander', 'mira_dreams']);

  s.connections.addAll([
    Connection(a: 'demo', b: 'aria_lune', status: 'connected'),
    Connection(a: 'demo', b: 'radu_beats', status: 'connected'),
    Connection(a: 'sofi_haven', b: 'demo', status: 'requested'),
  ]);

  var m = 0;
  void msg(String from, String to, String body, int hours, {bool read = true}) {
    s.messages.add(Message(
      id: 'seed_msg_${m++}',
      fromId: from,
      toId: to,
      body: body,
      createdAt: _ago(hours),
      read: read,
    ));
  }

  msg('aria_lune', 'demo', 'Hi! Your Spark mosaic is so close to mine.', 26);
  msg('demo', 'aria_lune', 'Haha thanks! Love your posts about record shops.', 25);
  msg('aria_lune', 'demo', 'Found a tiny shop in Cluj with vinyl for 5 lei. Come visit!', 5, read: false);
  msg('radu_beats', 'demo', 'Festival season is coming, are you in?', 20);
  msg('demo', 'radu_beats', 'Always. Which one first?', 19);

  return s;
}
