final RegExp _youtubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

bool isValidYouTubeVideoId(String value) {
  return _youtubeIdPattern.hasMatch(value.trim());
}

String? extractYouTubeVideoId(String input) {
  final raw = input.trim();
  if (raw.isEmpty) return null;

  if (isValidYouTubeVideoId(raw)) return raw;

  String normalized = raw;
  if (normalized.startsWith('youtu.be/')) {
    normalized = 'https://$normalized';
  } else if (!normalized.startsWith('http://') &&
      !normalized.startsWith('https://') &&
      (normalized.contains('youtube.com') ||
          normalized.contains('youtube-nocookie.com'))) {
    normalized = 'https://$normalized';
  }

  final uri = Uri.tryParse(normalized);
  if (uri != null && uri.host.isNotEmpty) {
    var host = uri.host.toLowerCase();
    if (host.startsWith('www.')) host = host.substring(4);

    if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
      final candidate = uri.pathSegments.first;
      if (isValidYouTubeVideoId(candidate)) return candidate;
    }

    final isYouTubeHost =
        host == 'youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'music.youtube.com' ||
        host == 'youtube-nocookie.com';

    if (isYouTubeHost) {
      final v = uri.queryParameters['v'];
      if (v != null && isValidYouTubeVideoId(v)) return v;

      final segments = uri.pathSegments;
      if (segments.length >= 2) {
        final first = segments[0].toLowerCase();
        final second = segments[1];
        if ((first == 'embed' ||
                first == 'v' ||
                first == 'live' ||
                first == 'shorts' ||
                first == 'e') &&
            isValidYouTubeVideoId(second)) {
          return second;
        }
      }

      final encoded = uri.queryParameters['u'];
      if (encoded != null && encoded.isNotEmpty) {
        final decoded = Uri.decodeComponent(encoded);
        final fromNested = extractYouTubeVideoId(decoded);
        if (fromNested != null) return fromNested;
      }
    }
  }

  final patterns = [
    RegExp(
      r'(?:(?:www\.)?youtube\.com\/(?:watch\?v=|embed\/|v\/|live\/|shorts\/)|youtu\.be\/)([A-Za-z0-9_-]{11})(?=$|[?&#/])',
    ),
    RegExp(
      r'(?:www\.)?youtube\.com\/watch\?.*[?&]v=([A-Za-z0-9_-]{11})(?=$|[?&#/])',
    ),
    RegExp(r'm\.youtube\.com.*[?&]v=([A-Za-z0-9_-]{11})(?=$|[?&#/])'),
    RegExp(r'music\.youtube\.com.*[?&]v=([A-Za-z0-9_-]{11})(?=$|[?&#/])'),
    RegExp(r'youtube\-nocookie\.com\/embed\/([A-Za-z0-9_-]{11})(?=$|[?&#/])'),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(raw);
    if (match != null && match.groupCount >= 1) {
      final candidate = match.group(1);
      if (candidate != null && isValidYouTubeVideoId(candidate)) {
        return candidate;
      }
    }
  }

  return null;
}
