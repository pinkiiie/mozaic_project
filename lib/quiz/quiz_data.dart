import 'personality.dart';

class Answer {
  const Answer(this.text, this.trait);

  final String text;
  final Trait trait;
}

class Question {
  const Question(this.section, this.prompt, this.answers);

  final String section;
  final String prompt;
  final List<Answer> answers;
}

/// Options are written in the order A-E from the report:
/// A = Openness, B = Conscientiousness, C = Extraversion,
/// D = Agreeableness, E = Emotional stability.
/// The app shuffles the order on screen, so people don't pick by habit.
Question _q(String section, String prompt, List<String> options) {
  return Question(section, prompt, [
    for (var i = 0; i < Trait.values.length; i++) Answer(options[i], Trait.values[i]),
  ]);
}

final List<Question> quizQuestions = [
  _q('Interests & Hobbies', 'What would you most enjoy doing on a free afternoon?', [
    "Exploring a new place or trying something I've never done.",
    'Organizing my room, planning my week or learning a new skill.',
    'Going out with friends or meeting new people.',
    'Helping someone or spending quality time with people I care about.',
    'Enjoying a peaceful afternoon by myself.',
  ]),
  _q('Interests & Hobbies', 'Which activity sounds most exciting to you?', [
    'Visiting an art exhibition or discovering a new culture.',
    'Completing a creative project from beginning to end.',
    'Attending a concert or social event.',
    'Joining a group activity where everyone can contribute.',
    'Going for a quiet walk or enjoying nature.',
  ]),
  _q('Interests & Hobbies', 'If you could learn something new, what would you choose?', [
    'Photography, art or a completely new creative skill.',
    'A practical skill that helps me achieve a personal goal.',
    'Public speaking, dancing or something I can do with others.',
    'A skill that allows me to support or collaborate with people.',
    'Meditation, journaling or something that helps me understand myself.',
  ]),
  _q('Music Preferences', 'What kind of music experience do you enjoy most?', [
    'Discovering new genres and unusual sounds.',
    'Listening to carefully arranged music with meaningful details.',
    'Energetic music that makes me want to dance or sing along.',
    'Songs that remind me of friends, memories or shared moments.',
    'Calm music that helps me relax and feel balanced.',
  ]),
  _q('Music Preferences', 'Imagine you are creating a playlist. What would be your main inspiration?', [
    'Different cultures, experimental sounds and unexpected combinations.',
    'A clear theme, carefully selected songs and a consistent mood.',
    'Songs that create excitement and bring people together.',
    'Songs that express emotions and connect with others.',
    'Soft and peaceful songs that create a comfortable atmosphere.',
  ]),
  _q('Colours & Aesthetics', 'Which visual atmosphere would you choose for your personal space?', [
    'An artistic space with unusual combinations and creative details.',
    'A clean, organized space where everything has its place.',
    'A vibrant space full of energy and eye-catching elements.',
    'A warm and welcoming space with personal touches.',
    'A simple, peaceful space with soft colours and natural elements.',
  ]),
  _q('Colours & Aesthetics', 'When creating a moodboard, what would you focus on most?', [
    'Mixing different ideas, textures and unexpected inspirations.',
    'Creating a balanced layout with consistent details.',
    'Choosing bold images that express confidence and energy.',
    'Including meaningful images that represent people and emotions.',
    'Creating a relaxing mood with harmonious and soft visuals.',
  ]),
  _q('Colours & Aesthetics', 'Which design direction feels most like your style?', [
    'Experimental, imaginative and unconventional.',
    'Minimal, structured and carefully arranged.',
    'Bold, expressive and full of personality.',
    'Warm, friendly and emotionally meaningful.',
    'Calm, balanced and timeless.',
  ]),
  _q('Fashion Styles', 'Which outfit would you most likely choose?', [
    'An unusual outfit with creative combinations and unique accessories.',
    'A neat and coordinated outfit with carefully selected pieces.',
    'A bold outfit that stands out and attracts attention.',
    'A comfortable outfit that reflects my personality and feels welcoming.',
    'A simple and relaxed outfit that makes me feel comfortable.',
  ]),
  _q('Fashion Styles', 'What matters most when choosing your personal style?', [
    'Expressing creativity and trying different looks.',
    'Having a consistent style and paying attention to details.',
    'Showing confidence and making a strong impression.',
    'Feeling authentic and comfortable around others.',
    'Feeling relaxed and staying true to myself.',
  ]),
  _q('Creative Activities', 'If you joined a creative project, what role would you prefer?', [
    'Coming up with new ideas and exploring different possibilities.',
    'Organizing the work and making sure everything is completed.',
    'Presenting ideas and motivating the group.',
    'Supporting teammates and helping everyone work together.',
    'Keeping the process calm and helping the team stay balanced.',
  ]),
  _q('Creative Activities', 'What would you do if your first creative idea did not work?', [
    'Try a completely different approach.',
    'Review the details and improve the original idea step by step.',
    'Share the idea with others and get their reactions.',
    'Ask others for feedback and find a solution together.',
    'Take a break, stay calm and return with a fresh perspective.',
  ]),
  _q('Creative Activities', 'Which creative challenge would you enjoy most?', [
    'Creating something original using unexpected materials.',
    'Designing a detailed project with a clear plan.',
    'Making a short video or presenting something to an audience.',
    'Creating something meaningful with a group of people.',
    'Making something peaceful and personal, such as a journal or artwork.',
  ]),
  _q('Creative Activities', 'When working with other people, what do you naturally contribute?', [
    'Fresh ideas and different perspectives.',
    'Structure, planning and attention to detail.',
    'Energy, enthusiasm and communication.',
    'Understanding, cooperation and encouragement.',
    'Patience, calmness and emotional balance.',
  ]),
  _q('Creative Activities', 'What would make you feel most satisfied after finishing a creative project?', [
    'Knowing I explored something new and original.',
    'Seeing that everything was completed successfully.',
    'Sharing my work and receiving positive reactions.',
    'Knowing that I created something meaningful with others.',
    'Feeling peaceful and happy with the final result.',
  ]),
];
