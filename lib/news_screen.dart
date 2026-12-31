import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:marquee/marquee.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'models/news_config_model.dart';
import 'models/news_media_model.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with WidgetsBindingObserver {
  final firestore = FirebaseFirestore.instance;

  // Firestore References (2-doc structure)
  final DocumentReference configRef = FirebaseFirestore.instance
      .collection('news')
      .doc('config');
  final DocumentReference mediaRef = FirebaseFirestore.instance
      .collection('news')
      .doc('media');

  bool showFirstAd = true;
  bool showTime = true;

  String currentTime = "";
  String currentDate = "";
  String displayText = "";

  Timer? clockTimer;
  Timer? flipTimer;
  Timer? bottomLeftImageTimer;
  int currentBottomLeftImageIndex = 0;
  List<String> currentBottomLeftImages = [];
  Timer? veryBottomImageTimer;
  int currentVeryBottomImageIndex = 0;
  List<String> currentVeryBottomImages = [];
  Timer? topRightImageTimer;
  int currentTopRightImageIndex = 0;
  List<String> currentTopRightImages = [];
  YoutubePlayerController? youtubeController;
  StreamSubscription<YoutubePlayerValue>? _playerStateSub;
  bool _hasHandledReady = false;
  String currentVideoId = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startClock();

    // 🔒 Force landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // 🔁 Start flip animation
    _startFlipTimer();

    // 🔁 Start bottom left image cycling
    _startBottomLeftImageTimer();

    // 🔁 Start very bottom image cycling
    _startVeryBottomImageTimer();

    // 🔁 Start top right image cycling
    _startTopRightImageTimer();
  }

  void _startTopRightImageTimer() {
    topRightImageTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      if (currentTopRightImages.length > 1) {
        setState(() {
          currentTopRightImageIndex =
              (currentTopRightImageIndex + 1) % currentTopRightImages.length;
        });
      }
    });
  }

  void _startVeryBottomImageTimer() {
    veryBottomImageTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      if (currentVeryBottomImages.length > 1) {
        setState(() {
          currentVeryBottomImageIndex =
              (currentVeryBottomImageIndex + 1) %
              currentVeryBottomImages.length;
        });
      }
    });
  }

  void _startBottomLeftImageTimer() {
    bottomLeftImageTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      print(
        'Timer fired - Images count: ${currentBottomLeftImages.length}, Current index: $currentBottomLeftImageIndex',
      );
      if (currentBottomLeftImages.length > 1) {
        setState(() {
          currentBottomLeftImageIndex =
              (currentBottomLeftImageIndex + 1) %
              currentBottomLeftImages.length;
          print('Updated index to: $currentBottomLeftImageIndex');
        });
      }
    });
  }

  void _startFlipTimer() {
    flipTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        showFirstAd = !showFirstAd;
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    flipTimer?.cancel();
    clockTimer?.cancel();
    bottomLeftImageTimer?.cancel();
    veryBottomImageTimer?.cancel();
    topRightImageTimer?.cancel();
    _playerStateSub?.cancel();
    youtubeController?.close();
    super.dispose();
    // Keep landscape orientation (user app stays in landscape)
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      youtubeController?.playVideo();
    } else if (state == AppLifecycleState.paused) {
      youtubeController?.pauseVideo();
    }
  }

  void startClock() {
    updateDateTime();

    clockTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      updateDateTime();
    });

    flipTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        showTime = !showTime;
        displayText = showTime ? currentTime : currentDate;
      });
    });
  }

  void updateDateTime() {
    final now = DateTime.now();

    final List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final List<String> days = [
      "Sunday",
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
    ];
    int hour = now.hour;
    String period = "AM";

    if (hour >= 12) {
      period = "PM";
      if (hour > 12) hour -= 12;
    }
    if (hour == 0) hour = 12;

    setState(() {
      currentTime =
          "${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period";

      currentDate =
          " ${days[now.weekday % 7]}\n ${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}";

      displayText = showTime ? displayText : currentDate;
    });
  }

  bool _listsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }

  KeyEventResult _handleTvKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final isCenterKey =
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.gameButtonA;

    if (!isCenterKey || youtubeController == null) {
      return KeyEventResult.ignored;
    }

    if (youtubeController!.value.playerState == PlayerState.playing) {
      youtubeController!.pauseVideo();
    } else {
      youtubeController!.playVideo();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleTvKey,
        child: StreamBuilder<DocumentSnapshot>(
          stream: configRef.snapshots(),
          builder: (context, configSnapshot) {
            // Parse config using model
            final config = NewsConfigModel.fromFirestore(
              configSnapshot.hasData && configSnapshot.data!.exists
                  ? configSnapshot.data!.data() as Map<String, dynamic>?
                  : null,
            );

            return StreamBuilder<DocumentSnapshot>(
              stream: mediaRef.snapshots(),
              builder: (context, mediaSnapshot) {
                // Parse media using model
                final media = NewsMediaModel.fromFirestore(
                  mediaSnapshot.hasData && mediaSnapshot.data!.exists
                      ? mediaSnapshot.data!.data() as Map<String, dynamic>?
                      : null,
                );

                // Calculate total ticker height for dynamic positioning
                final tickerHeight = _calculateTickerHeight(config, media);

                // Update top right images list and reset index if list changed
                final newTopRightImages = media.topRightImages;
                if (currentTopRightImages.isEmpty ||
                    currentTopRightImages.length != newTopRightImages.length ||
                    !_listsEqual(currentTopRightImages, newTopRightImages)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        currentTopRightImages = List.from(newTopRightImages);
                        currentTopRightImageIndex = 0;
                      });
                    }
                  });
                }

                // Get current top right image from array
                String topRightImage = "";
                if (currentTopRightImages.isNotEmpty) {
                  final safeIndex =
                      currentTopRightImageIndex % currentTopRightImages.length;
                  topRightImage = currentTopRightImages[safeIndex];
                }

                // Update current images list and reset index if list changed
                final newImages = media.bottomLeftImages;
                print('Firebase images: $newImages');
                if (currentBottomLeftImages.isEmpty ||
                    currentBottomLeftImages.length != newImages.length ||
                    !_listsEqual(currentBottomLeftImages, newImages)) {
                  print('Updating image list from Firebase');
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        currentBottomLeftImages = List.from(newImages);
                        currentBottomLeftImageIndex = 0;
                        print(
                          'Image list updated - Count: ${currentBottomLeftImages.length}',
                        );
                      });
                    }
                  });
                }

                // Get current bottom left image from array
                String bottomLeftImage = "";
                if (currentBottomLeftImages.isNotEmpty) {
                  final safeIndex =
                      currentBottomLeftImageIndex %
                      currentBottomLeftImages.length;
                  bottomLeftImage = currentBottomLeftImages[safeIndex];
                }

                // Update very bottom images list and reset index if list changed
                final newVeryBottomImages = media.veryBottomImages;
                if (currentVeryBottomImages.isEmpty ||
                    currentVeryBottomImages.length !=
                        newVeryBottomImages.length ||
                    !_listsEqual(
                      currentVeryBottomImages,
                      newVeryBottomImages,
                    )) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        currentVeryBottomImages = List.from(
                          newVeryBottomImages,
                        );
                        currentVeryBottomImageIndex = 0;
                      });
                    }
                  });
                }

                // Get current very bottom image from array
                String veryBottomImage = "";
                if (currentVeryBottomImages.isNotEmpty) {
                  final safeIndex =
                      currentVeryBottomImageIndex %
                      currentVeryBottomImages.length;
                  veryBottomImage = currentVeryBottomImages[safeIndex];
                }

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background Color
                    Container(color: Colors.black),

                    // YouTube Video - Full Screen
                    if (media.videoId.isNotEmpty)
                      _buildYouTubePlayer(media.videoId),

                    // Top Left Image Overlay
                    if (config.showTopLeft && media.topLeftImage.isNotEmpty)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Image.network(
                          media.topLeftImage,
                          width: MediaQuery.of(context).size.width * 0.55,
                          height: 70,
                          fit: BoxFit.fill,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),

                    // Top Right Image Overlay
                    if (config.showTopRight && topRightImage.isNotEmpty)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Image.network(
                          topRightImage,
                          key: ValueKey(topRightImage),
                          // width: 120,
                          // height: 70,
                          width: media.topRightWidth,
                          height: media.topRightHeight,
                          fit: BoxFit.fill,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),

                    // Right Sidebar - NEWS and Date/Time
                    if (config.showDateTime)
                      Positioned(
                        top: media.topRightHeight, // Below top right image
                        right: 0,
                        bottom: 120, // Above bottom elements
                        child: SizedBox(
                          width: 120,
                          child: Column(
                            children: [
                              // NEWS Title Section (Red)
                              // Container(
                              //   color: Colors.red,
                              //   alignment: Alignment.center,
                              //   child: Text(
                              //     "NEWS",
                              //     style: TextStyle(
                              //       color: Colors.white,
                              //       fontSize: 16,
                              //       fontWeight: FontWeight.bold,
                              //       letterSpacing: 4,
                              //     ),
                              //   ),
                              // ),
                              // Date/Time Section (Blue)
                              Container(
                                color: Color(0xFF0000FF),
                                alignment: Alignment.center,
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  displayText.replaceAll('\n', ' '),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Bottom Left Image
                    if (config.showBottomLeft && bottomLeftImage.isNotEmpty)
                      Positioned(
                        left: 0,
                        bottom:
                            70 +
                            tickerHeight, // Above very bottom image + tickers
                        child: SizedBox(
                          // width: 120,
                          // height: 90,
                          width: media.logoWidth,
                          height: media.logoHeight,
                          child: Image.network(
                            bottomLeftImage,
                            fit: BoxFit.fill,
                            errorBuilder: (_, __, ___) => const SizedBox(),
                          ),
                        ),
                      ),

                    // Bottom Right Image
                    if (config.showBottomRight &&
                        media.bottomRightImage.isNotEmpty)
                      Positioned(
                        right: 0,
                        bottom:
                            70 +
                            tickerHeight, // Above very bottom image + tickers
                        child: SizedBox(
                          // width: 120,
                          // height: 90,
                          width: media.logoWidth,
                          height: media.logoHeight,
                          child: Image.network(
                            media.bottomRightImage,
                            fit: BoxFit.fill,
                            errorBuilder: (_, __, ___) => const SizedBox(),
                          ),
                        ),
                      ),

                    // Very Bottom Image (100% width, cycles through multiple)
                    if (config.showVeryBottom && veryBottomImage.isNotEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: tickerHeight, // Above tickers
                        child: Image.network(
                          veryBottomImage,
                          key: ValueKey(veryBottomImage),
                          width: double.infinity,
                          height: 70,
                          fit: BoxFit.fill,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),

                    // Bottom Tickers (3 types stacked)
                    ..._buildAllTickers(config, media),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Build YouTube Player using stored videoId only
  Widget _buildYouTubePlayer(String storedVideoId) {
    final videoId = storedVideoId.trim();

    if (videoId.isEmpty) return const SizedBox();
    if (!RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
      return const SizedBox();
    }

    // Create controller if not exists
    if (youtubeController == null) {
      currentVideoId = videoId;
      _hasHandledReady = false;
      final controller = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          mute: false,
          loop: true,
          showControls: false,
          showFullscreenButton: false,
          enableCaption: false,
          enableKeyboard: false,
        ),
      );
      youtubeController = controller;
      _playerStateSub?.cancel();
      _playerStateSub = controller.stream.listen((value) {
        if (!mounted) return;
        if (value.isReady && !_hasHandledReady) {
          _hasHandledReady = true;
          controller.seekTo(seconds: 0);
          controller.playVideo();
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted &&
                youtubeController == controller &&
                controller.value.playerState != PlayerState.playing) {
              controller.playVideo();
            }
          });
        } else if (value.playerState == PlayerState.ended) {
          // Auto-replay when video ends
          controller.seekTo(seconds: 0);
          controller.playVideo();
        }
      });
    } else if (currentVideoId != videoId) {
      // Video ID changed from Firestore — load new video on existing controller
      currentVideoId = videoId;
      youtubeController!.loadVideoById(videoId: videoId);
    }

    return GestureDetector(
      onTap: () {
        // Tap anywhere to force video play (fallback for autoplay restrictions)
        if (youtubeController != null &&
            youtubeController!.value.playerState != PlayerState.playing) {
          print('Manual tap - forcing playback');
          youtubeController!.playVideo();
        }
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: 1920.0,
            height: 1080.0,
            child: YoutubePlayer(
              controller: youtubeController!,
              aspectRatio: 16 / 9,
              autoPlayWhenVisible: false,
              autoFullScreen: false,
              enableFullScreenOnVerticalDrag: false,
              builder: (context, player, controller) => player,
            ),
          ),
        ),
      ),
    );
  }

  /// Calculate total height of enabled tickers
  double _calculateTickerHeight(NewsConfigModel config, NewsMediaModel media) {
    double height = 0;
    const double tickerHeight = 50;

    if (config.updatesEnabled && media.updatesText.isNotEmpty) {
      height += tickerHeight;
    }
    if (config.breakingNewsEnabled && media.breakingNewsText.isNotEmpty) {
      height += tickerHeight;
    }
    if (config.advertisementEnabled && media.advertisementText.isNotEmpty) {
      height += tickerHeight;
    }

    return height;
  }

  /// Build all enabled tickers (stacked from bottom to top)
  List<Widget> _buildAllTickers(NewsConfigModel config, NewsMediaModel media) {
    List<Widget> tickers = [];
    double bottomOffset = 0;

    // Stack tickers from bottom to top: Updates, Breaking News, Advertisement

    // 1. Updates Ticker (bottom-most)
    if (config.updatesEnabled && media.updatesText.isNotEmpty) {
      tickers.add(
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomOffset,
          child: _buildTicker(
            text: media.updatesText,
            label: "UPDATES",
            labelImageUrl: media.updatesLabelImage,
            backgroundColor: Color(0xFF4CAF50), // Green
            labelColor: Color(0xFF2E7D32), // Dark Green
          ),
        ),
      );
      bottomOffset += 50;
    }

    // 2. Breaking News Ticker (middle)
    if (config.breakingNewsEnabled && media.breakingNewsText.isNotEmpty) {
      tickers.add(
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomOffset,
          child: _buildTicker(
            text: media.breakingNewsText,
            label: "BREAKING NEWS",
            labelImageUrl: media.breakingNewsLabelImage,
            backgroundColor: Color(0xFFD32F2F), // Red
            labelColor: Color(0xFF8B0000), // Dark Red
          ),
        ),
      );
      bottomOffset += 50;
    }

    // 3. Advertisement Ticker (top-most)
    if (config.advertisementEnabled && media.advertisementText.isNotEmpty) {
      tickers.add(
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomOffset,
          child: _buildTicker(
            text: media.advertisementText,
            label: "Ads",
            labelImageUrl: media.advertisementLabelImage,
            backgroundColor: Colors.blue, // Orange
            labelColor: Color(0xFFE65100), // Dark Orange
          ),
        ),
      );
    }

    return tickers;
  }

  /// Build single ticker with custom styling
  Widget _buildTicker({
    required String text,
    required String label,
    String? labelImageUrl,
    required Color backgroundColor,
    required Color labelColor,
  }) {
    final bool hasImage = labelImageUrl != null && labelImageUrl.isNotEmpty;

    return Container(
      height: 50,
      color: backgroundColor,
      child: Row(
        children: [
          // Label (Image or Text)
          Container(
            width: 160,
            color: hasImage ? Colors.transparent : labelColor,
            alignment: Alignment.center,
            child: hasImage
                ? Image.network(
                    labelImageUrl,
                    width: 160,
                    height: 50,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) {
                      print('Error loading ticker image: $error');
                      // Fallback to text if image fails to load
                      return Container(
                        width: 160,
                        height: 50,
                        color: labelColor,
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      // Show loading indicator
                      return Container(
                        width: 160,
                        height: 50,
                        color: labelColor,
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      );
                    },
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
          // Scrolling Text
          Expanded(
            child: Marquee(
              text: text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.normal,
              ),
              scrollAxis: Axis.horizontal,
              blankSpace: 50,
              velocity: 40,
              pauseAfterRound: const Duration(seconds: 1),
            ),
          ),
        ],
      ),
    );
  }
}

class BreakingNewsTicker extends StatefulWidget {
  final String text;

  const BreakingNewsTicker({super.key, required this.text});

  @override
  State<BreakingNewsTicker> createState() => _BreakingNewsTickerState();
}

class _BreakingNewsTickerState extends State<BreakingNewsTicker>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    );

    animation = Tween<double>(begin: 1.0, end: -1.0).animate(controller);

    controller.repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              animation.value * MediaQuery.of(context).size.width,
              0,
            ),
            child: child,
          );
        },
        child: Text(
          widget.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
