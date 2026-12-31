/// Model for news configuration data from Firestore
/// Contains only visibility switches used in admin panel
class NewsConfigModel {
  // Visibility switches
  final bool showBottomLeft;
  final bool showBottomRight;
  final bool showSlider;
  final bool showTopLeft;
  final bool showTopRight;
  final bool showVeryBottom;
  final bool showTicker;
  final bool showDateTime;

  // Ticker switches (3 types)
  final bool advertisementEnabled;
  final bool breakingNewsEnabled;
  final bool updatesEnabled;

  // Text and logo flags
  final bool showFirstText;
  final bool showFirstTextLogo;
  final bool showSecondText;
  final bool showSecondTextLogo;
  final bool showThirdText;
  final bool showThirdTextLogo;
  final bool showLogo;

  NewsConfigModel({
    this.showBottomLeft = false,
    this.showBottomRight = false,
    this.showSlider = false,
    this.showTopLeft = false,
    this.showTopRight = false,
    this.showVeryBottom = false,
    this.showTicker = false,
    this.showDateTime = false,
    this.advertisementEnabled = false,
    this.breakingNewsEnabled = false,
    this.updatesEnabled = false,
    this.showFirstText = false,
    this.showFirstTextLogo = false,
    this.showSecondText = false,
    this.showSecondTextLogo = false,
    this.showThirdText = false,
    this.showThirdTextLogo = false,
    this.showLogo = false,
  });

  /// Create model from Firestore document data
  factory NewsConfigModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) return NewsConfigModel();

    return NewsConfigModel(
      showBottomLeft: data['bottomLeft'] ?? false,
      showBottomRight: data['bottomRight'] ?? false,
      showSlider: data['slider'] ?? false,
      showTopLeft: data['topLeft'] ?? false,
      showTopRight: data['topRight'] ?? false,
      showVeryBottom: data['veryBottom'] ?? false,
      showTicker: data['ticker'] ?? false,
      showDateTime: data['dateTime'] ?? false,
      advertisementEnabled: data['advertisement_enabled'] ?? false,
      breakingNewsEnabled: data['breaking_news_enabled'] ?? false,
      updatesEnabled: data['updates_enabled'] ?? false,
      showFirstText: data['first_text'] ?? false,
      showFirstTextLogo: data['firsttextlogo'] ?? false,
      showSecondText: data['second_text'] ?? false,
      showSecondTextLogo: data['secondtextlogo'] ?? false,
      showThirdText: data['third_text'] ?? false,
      showThirdTextLogo: data['thirdtextlogo'] ?? false,
      showLogo: data['logo'] ?? false,
    );
  }

  /// Convert model to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'bottomLeft': showBottomLeft,
      'bottomRight': showBottomRight,
      'slider': showSlider,
      'topLeft': showTopLeft,
      'topRight': showTopRight,
      'veryBottom': showVeryBottom,
      'ticker': showTicker,
      'dateTime': showDateTime,
      'advertisement_enabled': advertisementEnabled,
      'breaking_news_enabled': breakingNewsEnabled,
      'updates_enabled': updatesEnabled,
      'first_text': showFirstText,
      'firsttextlogo': showFirstTextLogo,
      'second_text': showSecondText,
      'secondtextlogo': showSecondTextLogo,
      'third_text': showThirdText,
      'thirdtextlogo': showThirdTextLogo,
      'logo': showLogo,
    };
  }

  /// Create a copy with updated values
  NewsConfigModel copyWith({
    bool? showBottomLeft,
    bool? showBottomRight,
    bool? showSlider,
    bool? showTopLeft,
    bool? showTopRight,
    bool? showVeryBottom,
    bool? showTicker,
    bool? showDateTime,
    bool? advertisementEnabled,
    bool? breakingNewsEnabled,
    bool? updatesEnabled,
    bool? showFirstText,
    bool? showFirstTextLogo,
    bool? showSecondText,
    bool? showSecondTextLogo,
    bool? showThirdText,
    bool? showThirdTextLogo,
    bool? showLogo,
  }) {
    return NewsConfigModel(
      showBottomLeft: showBottomLeft ?? this.showBottomLeft,
      showBottomRight: showBottomRight ?? this.showBottomRight,
      showSlider: showSlider ?? this.showSlider,
      showTopLeft: showTopLeft ?? this.showTopLeft,
      showTopRight: showTopRight ?? this.showTopRight,
      showVeryBottom: showVeryBottom ?? this.showVeryBottom,
      showTicker: showTicker ?? this.showTicker,
      showDateTime: showDateTime ?? this.showDateTime,
      advertisementEnabled: advertisementEnabled ?? this.advertisementEnabled,
      breakingNewsEnabled: breakingNewsEnabled ?? this.breakingNewsEnabled,
      updatesEnabled: updatesEnabled ?? this.updatesEnabled,
      showFirstText: showFirstText ?? this.showFirstText,
      showFirstTextLogo: showFirstTextLogo ?? this.showFirstTextLogo,
      showSecondText: showSecondText ?? this.showSecondText,
      showSecondTextLogo: showSecondTextLogo ?? this.showSecondTextLogo,
      showThirdText: showThirdText ?? this.showThirdText,
      showThirdTextLogo: showThirdTextLogo ?? this.showThirdTextLogo,
      showLogo: showLogo ?? this.showLogo,
    );
  }
}
