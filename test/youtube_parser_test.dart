import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utils/youtube_parser.dart';

void main() {
  group('extractYouTubeVideoId', () {
    const id = 'dQw4w9WgXcQ';

    final validCases = <String>[
      id,
      'https://www.youtube.com/watch?v=$id',
      'http://www.youtube.com/watch?v=$id',
      'https://youtube.com/watch?v=$id',
      'https://www.youtube.com/watch?v=$id&t=120s',
      'https://www.youtube.com/watch?v=$id&list=PLAYLIST_ID',
      'https://www.youtube.com/watch?v=$id&feature=share',
      'https://youtu.be/$id',
      'http://youtu.be/$id',
      'https://youtu.be/$id?t=30',
      'https://www.youtube.com/embed/$id',
      'https://youtube.com/embed/$id',
      'https://www.youtube.com/v/$id',
      'https://www.youtube.com/shorts/$id',
      'https://youtube.com/shorts/$id',
      'https://m.youtube.com/watch?v=$id',
      'https://m.youtube.com/shorts/$id',
      'https://music.youtube.com/watch?v=$id',
      'https://www.youtube-nocookie.com/embed/$id',
      'https://www.youtube.com/watch?v=$id&si=abc123',
      'https://www.youtube.com/live/$id?si=O_67nnC_Epspo9UZ',
      'https://youtu.be/$id?si=xyz',
      'youtu.be/$id',
      'youtube.com/watch?v=$id',
    ];

    for (final input in validCases) {
      test('extracts ID from: $input', () {
        expect(extractYouTubeVideoId(input), id);
      });
    }

    final invalidCases = <String>[
      '',
      '   ',
      'https://example.com/watch?v=$id',
      'https://www.youtube.com/',
      'https://www.youtube.com/watch?v=short',
      'https://youtu.be/too_long_video_id_123',
      'not a url',
    ];

    for (final input in invalidCases) {
      test('returns null for invalid input: $input', () {
        expect(extractYouTubeVideoId(input), isNull);
      });
    }
  });

  group('isValidYouTubeVideoId', () {
    test('accepts valid 11-char ID', () {
      expect(isValidYouTubeVideoId('dQw4w9WgXcQ'), isTrue);
    });

    test('rejects invalid characters', () {
      expect(isValidYouTubeVideoId('dQw4w9WgXc!'), isFalse);
    });

    test('rejects invalid length', () {
      expect(isValidYouTubeVideoId('dQw4w9WgXc'), isFalse);
      expect(isValidYouTubeVideoId('dQw4w9WgXcQz'), isFalse);
    });
  });
}
