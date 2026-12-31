/// Model for news media data from Firestore
class NewsMediaModel {
  // Image URLs
  final String topLeftImage;
  final List<String> topRightImages;
  final List<String> bottomLeftImages;
  final String bottomRightImage;
  final List<String> veryBottomImages;

  // Logo dimensions (topRight image)
  final double logoWidth;
  final double logoHeight;

  // Top Right Image dimensions
  final double topRightWidth;
  final double topRightHeight;

  // Video
  final String videoId;

  // Legacy Ticker
  final String tickerText;
  final String tickerLabelText;

  // Ticker texts (3 types)
  final String advertisementText;
  final String breakingNewsText;
  final String updatesText;

  // Ticker label images (3 types)
  final String advertisementLabelImage;
  final String breakingNewsLabelImage;
  final String updatesLabelImage;

  // // Text content
  // final String firstText;
  // final String secondText;
  // final String thirdText;

  NewsMediaModel({
    this.topLeftImage = "",
    this.topRightImages = const [],
    this.bottomLeftImages = const [],
    this.bottomRightImage = "",
    this.veryBottomImages = const [],
    this.logoWidth = 120.0,
    this.logoHeight = 70.0,
    this.topRightWidth = 120.0,
    this.topRightHeight = 70.0,
    this.videoId = "",
    this.tickerText = "",
    this.tickerLabelText = "UPDATES",
    this.advertisementText = "",
    this.breakingNewsText = "",
    this.updatesText = "",
    this.advertisementLabelImage = "",
    this.breakingNewsLabelImage = "",
    this.updatesLabelImage = "",
    // this.firstText = "",
    // this.secondText = "",
    // this.thirdText = "",
  });

  /// Create model from Firestore document data
  factory NewsMediaModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) return NewsMediaModel();

    // Handle top_right as array or legacy string
    List<String> topRight = [];
    if (data['top_right'] is List) {
      topRight = List<String>.from(data['top_right'] ?? []);
    } else if (data['top_right'] is String &&
        (data['top_right'] as String).isNotEmpty) {
      topRight = [data['top_right']];
    }

    // Handle bottom_left as array or legacy string
    List<String> bottomLeft = [];
    if (data['bottom_left'] is List) {
      bottomLeft = List<String>.from(data['bottom_left'] ?? []);
    } else if (data['bottom_left'] is String &&
        (data['bottom_left'] as String).isNotEmpty) {
      bottomLeft = [data['bottom_left']];
    }

    // Handle very_bottom as array or legacy string
    List<String> veryBottom = [];
    if (data['very_bottom'] is List) {
      veryBottom = List<String>.from(data['very_bottom'] ?? []);
    } else if (data['very_bottom'] is String &&
        (data['very_bottom'] as String).isNotEmpty) {
      veryBottom = [data['very_bottom']];
    }

    return NewsMediaModel(
      topLeftImage: data['top_left'] ?? "",
      topRightImages: topRight,
      bottomLeftImages: bottomLeft,
      bottomRightImage: data['bottom_right'] ?? "",
      veryBottomImages: veryBottom,
      logoWidth: (data['logo_width'] ?? 120.0).toDouble(),
      logoHeight: (data['logo_height'] ?? 70.0).toDouble(),
      topRightWidth: (data['top_right_width'] ?? 120.0).toDouble(),
      topRightHeight: (data['top_right_height'] ?? 70.0).toDouble(),
      videoId: data['videoId'] ?? "",
      tickerText: data['ticker_text'] ?? "",
      tickerLabelText: data['ticker_label'] ?? "UPDATES",
      advertisementText: data['advertisement_text'] ?? "",
      breakingNewsText: data['breaking_news_text'] ?? "",
      updatesText: data['updates_text'] ?? "",
      advertisementLabelImage: data['advertisement_label_image'] ?? "",
      breakingNewsLabelImage: data['breaking_news_label_image'] ?? "",
      updatesLabelImage: data['updates_label_image'] ?? "",
      // firstText: data['first_text_content'] ?? "",
      // secondText: data['second_text_content'] ?? "",
      // thirdText: data['third_text_content'] ?? "",
    );
  }

  /// Convert model to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'top_left': topLeftImage,
      'top_right': topRightImages,
      'bottom_left': bottomLeftImages,
      'bottom_right': bottomRightImage,
      'very_bottom': veryBottomImages,
      'logo_width': logoWidth,
      'logo_height': logoHeight,
      'top_right_width': topRightWidth,
      'top_right_height': topRightHeight,
      'videoId': videoId,
      'ticker_text': tickerText,
      'ticker_label': tickerLabelText,
      'advertisement_text': advertisementText,
      'breaking_news_text': breakingNewsText,
      'updates_text': updatesText,
      'advertisement_label_image': advertisementLabelImage,
      'breaking_news_label_image': breakingNewsLabelImage,
      'updates_label_image': updatesLabelImage,
      // 'first_text_content': firstText,
      // 'second_text_content': secondText,
      // 'third_text_content': thirdText,
    };
  }

  /// Create a copy with updated values
  NewsMediaModel copyWith({
    String? topLeftImage,
    List<String>? topRightImages,
    List<String>? bottomLeftImages,
    String? bottomRightImage,
    List<String>? veryBottomImages,
    double? logoWidth,
    double? logoHeight,
    double? topRightWidth,
    double? topRightHeight,
    String? videoId,
    String? tickerText,
    String? tickerLabelText,
    String? advertisementText,
    String? breakingNewsText,
    String? updatesText,
    String? advertisementLabelImage,
    String? breakingNewsLabelImage,
    String? updatesLabelImage,
    String? firstText,
    String? secondText,
    String? thirdText,
  }) {
    return NewsMediaModel(
      topLeftImage: topLeftImage ?? this.topLeftImage,
      topRightImages: topRightImages ?? this.topRightImages,
      bottomLeftImages: bottomLeftImages ?? this.bottomLeftImages,
      bottomRightImage: bottomRightImage ?? this.bottomRightImage,
      veryBottomImages: veryBottomImages ?? this.veryBottomImages,
      logoWidth: logoWidth ?? this.logoWidth,
      logoHeight: logoHeight ?? this.logoHeight,
      topRightWidth: topRightWidth ?? this.topRightWidth,
      topRightHeight: topRightHeight ?? this.topRightHeight,
      videoId: videoId ?? this.videoId,
      tickerText: tickerText ?? this.tickerText,
      tickerLabelText: tickerLabelText ?? this.tickerLabelText,
      advertisementText: advertisementText ?? this.advertisementText,
      breakingNewsText: breakingNewsText ?? this.breakingNewsText,
      updatesText: updatesText ?? this.updatesText,
      advertisementLabelImage:
          advertisementLabelImage ?? this.advertisementLabelImage,
      breakingNewsLabelImage:
          breakingNewsLabelImage ?? this.breakingNewsLabelImage,
      updatesLabelImage: updatesLabelImage ?? this.updatesLabelImage,
      // firstText: firstText ?? this.firstText,
      // secondText: secondText ?? this.secondText,
      // thirdText: thirdText ?? this.thirdText,
    );
  }

  /// Backward-compatible helper for older single-image usage.
  String get topRightImage =>
      topRightImages.isNotEmpty ? topRightImages.first : "";
}
