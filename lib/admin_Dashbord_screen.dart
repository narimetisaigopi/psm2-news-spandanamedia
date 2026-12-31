import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/admin_login_screen.dart';
import 'package:flutter_application_1/firebase_init_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'models/news_config_model.dart';
import 'models/news_media_model.dart';
import 'utils/youtube_parser.dart';
import 'utils/tv_remote_navigation.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final firestore = FirebaseFirestore.instance;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;

  // Firestore References (Optimized: 2 documents instead of 5)
  final configRef = FirebaseFirestore.instance.collection('news').doc('config');
  final mediaRef = FirebaseFirestore.instance.collection('news').doc('media');

  // Ticker Controllers (3 types)
  final TextEditingController advertisementController = TextEditingController();
  final TextEditingController breakingNewsController = TextEditingController();
  final TextEditingController updatesController = TextEditingController();

  // Ticker Label Image Controllers (3 types)
  final TextEditingController advertisementLabelImageController =
      TextEditingController();
  final TextEditingController breakingNewsLabelImageController =
      TextEditingController();
  final TextEditingController updatesLabelImageController =
      TextEditingController();

  // Text Content Controllers
  final TextEditingController firstTextController = TextEditingController();
  final TextEditingController secondTextController = TextEditingController();
  final TextEditingController thirdTextController = TextEditingController();

  // Video Controller
  final TextEditingController videoController = TextEditingController();

  // Video preview
  YoutubePlayerController? _previewController;
  String? _extractedVideoId;
  bool _showVideoPreview = false;

  // Image Controllers
  final TextEditingController topLeftImageController = TextEditingController();
  // Top Right now supports multiple images
  List<String> topRightImages = [];
  // Bottom Left now supports multiple images
  List<String> bottomLeftImages = [];
  final TextEditingController bottomRightImageController =
      TextEditingController();
  // Very Bottom now supports multiple images
  List<String> veryBottomImages = [];

  // Logo (Top Right) Dimensions Controllers
  final TextEditingController logoWidthController = TextEditingController();
  final TextEditingController logoHeightController = TextEditingController();

  // Top Right Image Dimensions Controllers
  final TextEditingController topRightWidthController = TextEditingController();
  final TextEditingController topRightHeightController =
      TextEditingController();

  // Image Switches State
  bool bottomLeftSwitch = false;
  bool bottomRightSwitch = false;
  bool topLeftSwitch = false;
  bool topRightSwitch = false;
  bool veryBottomSwitch = false;
  bool advertisementSwitch = false;
  bool breakingNewsSwitch = false;
  bool updatesSwitch = false;
  bool dateTimeSwitch = false;

  // Text and Logo Switches
  bool showFirstTextSwitch = false;
  bool showFirstTextLogoSwitch = false;
  bool showSecondTextSwitch = false;
  bool showSecondTextLogoSwitch = false;
  bool showThirdTextSwitch = false;
  bool showThirdTextLogoSwitch = false;
  bool showLogoSwitch = false;

  @override
  void initState() {
    super.initState();

    // 🔒 Enforce portrait orientation for admin
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    loadAllData();
  }

  @override
  void dispose() {
    _previewController?.close();
    super.dispose();
  }

  /// Load all data from Firestore (Optimized: 2 reads instead of 5)
  Future<void> loadAllData() async {
    try {
      // Load Config using model
      final configDoc = await configRef.get();
      final config = NewsConfigModel.fromFirestore(
        configDoc.exists ? configDoc.data() : null,
      );

      // Update switches from model
      bottomLeftSwitch = config.showBottomLeft;
      bottomRightSwitch = config.showBottomRight;
      topLeftSwitch = config.showTopLeft;
      topRightSwitch = config.showTopRight;
      veryBottomSwitch = config.showVeryBottom;
      dateTimeSwitch = config.showDateTime;

      // Load ticker switches from model
      advertisementSwitch = config.advertisementEnabled;
      breakingNewsSwitch = config.breakingNewsEnabled;
      updatesSwitch = config.updatesEnabled;

      // Load text and logo switches from model
      showFirstTextSwitch = config.showFirstText;
      showFirstTextLogoSwitch = config.showFirstTextLogo;
      showSecondTextSwitch = config.showSecondText;
      showSecondTextLogoSwitch = config.showSecondTextLogo;
      showThirdTextSwitch = config.showThirdText;
      showThirdTextLogoSwitch = config.showThirdTextLogo;
      showLogoSwitch = config.showLogo;

      // Load Media using model
      final mediaDoc = await mediaRef.get();
      final media = NewsMediaModel.fromFirestore(
        mediaDoc.exists ? mediaDoc.data() : null,
      );

      // Update controllers from model
      topLeftImageController.text = media.topLeftImage;
      topRightImages = List.from(media.topRightImages);
      bottomLeftImages = List.from(media.bottomLeftImages);
      bottomRightImageController.text = media.bottomRightImage;
      veryBottomImages = List.from(media.veryBottomImages);
      videoController.text = media.videoId;

      // Load logo dimensions
      logoWidthController.text = media.logoWidth.toString();
      logoHeightController.text = media.logoHeight.toString();

      // Load top right image dimensions
      topRightWidthController.text = media.topRightWidth.toString();
      topRightHeightController.text = media.topRightHeight.toString();

      // Load ticker texts from model
      advertisementController.text = media.advertisementText;
      breakingNewsController.text = media.breakingNewsText;
      updatesController.text = media.updatesText;

      // Load ticker label images from model
      advertisementLabelImageController.text = media.advertisementLabelImage;
      breakingNewsLabelImageController.text = media.breakingNewsLabelImage;
      updatesLabelImageController.text = media.updatesLabelImage;

      // Load text content from model
      // firstTextController.text = media.firstText;
      // secondTextController.text = media.secondText;
      // thirdTextController.text = media.thirdText;

      setState(() {}); // Refresh UI after loading all data
    } catch (e) {
      _showSnackBar("Error loading data: $e");
    }
  }

  /// UPDATE TICKERS (3 types)
  Future<void> updateTickers() async {
    try {
      String advertisement = advertisementController.text.trim();
      String breakingNews = breakingNewsController.text.trim();
      String updates = updatesController.text.trim();

      print('=== Updating Tickers ===');
      print(
        'Advertisement Label Image: ${advertisementLabelImageController.text}',
      );
      print(
        'Breaking News Label Image: ${breakingNewsLabelImageController.text}',
      );
      print('Updates Label Image: ${updatesLabelImageController.text}');

      final confirm = await _showConfirmDialog(
        'Update Tickers',
        'Are you sure you want to update all ticker texts and settings?',
      );
      if (!confirm) return;

      // Load current media data and update with new ticker texts using model
      final currentMedia = await mediaRef.get();
      final existingMedia = NewsMediaModel.fromFirestore(
        currentMedia.exists ? currentMedia.data() : null,
      );

      final media = existingMedia.copyWith(
        advertisementText: advertisement,
        breakingNewsText: breakingNews,
        updatesText: updates,
        advertisementLabelImage: advertisementLabelImageController.text.trim(),
        breakingNewsLabelImage: breakingNewsLabelImageController.text.trim(),
        updatesLabelImage: updatesLabelImageController.text.trim(),
      );

      print('Media object to save:');
      print(media.toFirestore());

      await mediaRef.set(media.toFirestore(), SetOptions(merge: true));

      // Load current config and update ticker switches using copyWith
      final currentConfig = await configRef.get();
      final existingConfig = NewsConfigModel.fromFirestore(
        currentConfig.exists ? currentConfig.data() : null,
      );

      final config = existingConfig.copyWith(
        advertisementEnabled: advertisementSwitch,
        breakingNewsEnabled: breakingNewsSwitch,
        updatesEnabled: updatesSwitch,
      );
      await configRef.set(config.toFirestore(), SetOptions(merge: true));

      _showSnackBar("Tickers Updated Successfully");
    } catch (e) {
      print('Error in updateTickers: $e');
      _showSnackBar("Error updating tickers: $e");
    }
  }

  /// UPDATE TEXT AND FLAGS
  Future<void> updateTextAndFlags() async {
    try {
      final confirm = await _showConfirmDialog(
        'Update Text & Flags',
        'Are you sure you want to update text content and visibility flags?',
      );
      if (!confirm) return;

      // Load current media data and update with new text content using model
      final currentMedia = await mediaRef.get();
      final existingMedia = NewsMediaModel.fromFirestore(
        currentMedia.exists ? currentMedia.data() : null,
      );

      final media = existingMedia.copyWith(
        firstText: firstTextController.text.trim(),
        secondText: secondTextController.text.trim(),
        thirdText: thirdTextController.text.trim(),
      );

      await mediaRef.set(media.toFirestore(), SetOptions(merge: true));

      // Load current config and update with new flags using model
      final currentConfig = await configRef.get();
      final existingConfig = NewsConfigModel.fromFirestore(
        currentConfig.exists ? currentConfig.data() : null,
      );

      final config = existingConfig.copyWith(
        showFirstText: showFirstTextSwitch,
        showFirstTextLogo: showFirstTextLogoSwitch,
        showSecondText: showSecondTextSwitch,
        showSecondTextLogo: showSecondTextLogoSwitch,
        showThirdText: showThirdTextSwitch,
        showThirdTextLogo: showThirdTextLogoSwitch,
        showLogo: showLogoSwitch,
      );

      await configRef.set(config.toFirestore(), SetOptions(merge: true));

      _showSnackBar("Text & Flags Updated Successfully");
    } catch (e) {
      _showSnackBar("Error updating text and flags: $e");
    }
  }

  /// Extract YouTube videoId from URL patterns or raw 11-char ID
  String? _extractYouTubeVideoId(String input) {
    return extractYouTubeVideoId(input);
  }

  /// Preview video from YouTube videoId
  Future<void> _previewVideo() async {
    final videoId = _extractYouTubeVideoId(videoController.text);

    if (videoId == null) {
      _previewController?.close();
      _previewController = null;
      _showSnackBar(
        "❌ Invalid YouTube input. Enter a valid YouTube URL or 11-character video ID.",
      );
      setState(() {
        _showVideoPreview = false;
        _extractedVideoId = null;
      });
      return;
    }

    final oldController = _previewController;
    _previewController = null;
    setState(() {
      _showVideoPreview = false;
    });
    oldController?.close();

    await Future<void>.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    _previewController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        mute: false,
        showControls: true,
        showFullscreenButton: true,
      ),
    );

    setState(() {
      _extractedVideoId = videoId;
      _showVideoPreview = true;
    });

    _showSnackBar("✅ Video loaded: $videoId");
  }

  /// UPDATE VIDEO
  Future<void> updateVideo() async {
    try {
      final videoId = _extractYouTubeVideoId(videoController.text);

      if (videoId == null || videoId.isEmpty) {
        _showSnackBar("❌ Please enter a valid YouTube URL or video ID");
        return;
      }

      final confirm = await _showConfirmDialog(
        'Update Video',
        'Save this video to the news screen?',
      );
      if (!confirm) return;

      // Save the extracted video ID
      await mediaRef.set({"videoId": videoId}, SetOptions(merge: true));

      // Keep video ID format in input
      videoController.text = videoId;

      _showSnackBar("✅ Video Updated Successfully!");
    } catch (e) {
      _showSnackBar("❌ Error updating video: $e");
    }
  }

  /// UPDATE APP SWITCHES
  Future<void> updateAppSwitches() async {
    try {
      final confirm = await _showConfirmDialog(
        'Update Switches',
        'Are you sure you want to update the image visibility switches?',
      );
      if (!confirm) return;

      // Load current config and update with new switches using copyWith
      final currentConfig = await configRef.get();
      final existingConfig = NewsConfigModel.fromFirestore(
        currentConfig.exists ? currentConfig.data() : null,
      );

      final config = existingConfig.copyWith(
        showBottomLeft: bottomLeftSwitch,
        showBottomRight: bottomRightSwitch,
        showTopLeft: topLeftSwitch,
        showTopRight: topRightSwitch,
        showVeryBottom: veryBottomSwitch,
        showDateTime: dateTimeSwitch,
        advertisementEnabled: advertisementSwitch,
        breakingNewsEnabled: breakingNewsSwitch,
        updatesEnabled: updatesSwitch,
      );

      await configRef.set(config.toFirestore(), SetOptions(merge: true));
      _showSnackBar("Image Switches Updated Successfully");
    } catch (e) {
      _showSnackBar("Error updating switches: $e");
    }
  }

  /// UPDATE IMAGES (5 spots)
  Future<void> updateImages() async {
    try {
      final confirm = await _showConfirmDialog(
        'Update Images',
        'Are you sure you want to update the images and their visibility switches?',
      );
      if (!confirm) return;

      // Auto-update switches based on image presence
      setState(() {
        topLeftSwitch = topLeftImageController.text.trim().isNotEmpty;
        topRightSwitch = topRightImages.isNotEmpty;
        bottomLeftSwitch = bottomLeftImages.isNotEmpty;
        bottomRightSwitch = bottomRightImageController.text.trim().isNotEmpty;
        veryBottomSwitch = veryBottomImages.isNotEmpty;
      });

      // Create media model (load current data first to preserve video/ticker)
      final currentMedia = await mediaRef.get();
      final existingMedia = NewsMediaModel.fromFirestore(
        currentMedia.exists ? currentMedia.data() : null,
      );

      // Update with new image data
      final media = existingMedia.copyWith(
        topLeftImage: topLeftImageController.text,
        topRightImages: topRightImages,
        bottomLeftImages: bottomLeftImages,
        bottomRightImage: bottomRightImageController.text,
        veryBottomImages: veryBottomImages,
        logoWidth: double.tryParse(logoWidthController.text) ?? 120.0,
        logoHeight: double.tryParse(logoHeightController.text) ?? 70.0,
        topRightWidth: double.tryParse(topRightWidthController.text) ?? 120.0,
        topRightHeight: double.tryParse(topRightHeightController.text) ?? 70.0,
      );

      await mediaRef.set(media.toFirestore(), SetOptions(merge: true));

      // Load current config and update the switches using copyWith
      final currentConfig = await configRef.get();
      final existingConfig = NewsConfigModel.fromFirestore(
        currentConfig.exists ? currentConfig.data() : null,
      );

      final config = existingConfig.copyWith(
        showBottomLeft: bottomLeftSwitch,
        showBottomRight: bottomRightSwitch,
        showTopLeft: topLeftSwitch,
        showTopRight: topRightSwitch,
        showVeryBottom: veryBottomSwitch,
        showDateTime: dateTimeSwitch,
      );

      await configRef.set(config.toFirestore(), SetOptions(merge: true));

      _showSnackBar("Images & Switches Updated Successfully");
    } catch (e) {
      _showSnackBar("Error updating images: $e");
    }
  }

  void _showSnackBar(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  /// Show confirmation dialog
  Future<bool> _showConfirmDialog(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Show full image in dialog
  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image, size: 100),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Update switch based on image controller
  void _updateSwitchForImage(TextEditingController controller, bool hasImage) {
    if (controller == topLeftImageController) {
      topLeftSwitch = hasImage;
    } else if (controller == bottomRightImageController) {
      bottomRightSwitch = hasImage;
    }
  }

  /// Compress image before upload
  Future<File?> _compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpg';

      final XFile? compressedFile =
          await FlutterImageCompress.compressAndGetFile(
            file.path,
            targetPath,
            quality: 70,
            minWidth: 1024,
            minHeight: 1024,
            format: CompressFormat.jpeg,
          );

      if (compressedFile != null) {
        final originalSize = await file.length();
        final compressedSize = await File(compressedFile.path).length();
        final reduction = ((originalSize - compressedSize) / originalSize * 100)
            .toStringAsFixed(1);
        print(
          '✓ Image compressed: ${(originalSize / 1024).toStringAsFixed(1)}KB → ${(compressedSize / 1024).toStringAsFixed(1)}KB ($reduction% reduction)',
        );
        return File(compressedFile.path);
      }

      return file; // Return original if compression fails
    } catch (e) {
      print('⚠ Compression failed: $e');
      return file; // Return original if error
    }
  }

  /// Add image to bottom left list
  Future<void> _addBottomLeftImage() async {
    try {
      // Pick image
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isUploading = true);
      _showSnackBar('Uploading image...');

      // Use timestamp for unique filename
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = image.name.split('.').last.toLowerCase();
      final String fileName = 'image_$timestamp.$extension';
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('images/bottom_left')
          .child(fileName);

      // Compress and upload file
      final File file = File(image.path);
      _showSnackBar('Compressing image...');
      final File? compressedFile = await _compressImage(file);

      if (compressedFile == null) {
        setState(() => _isUploading = false);
        _showSnackBar('❌ Error compressing image');
        return;
      }

      _showSnackBar('Uploading compressed image...');
      final UploadTask uploadTask = storageRef.putFile(compressedFile);

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      // Add to list
      setState(() {
        bottomLeftImages.add(downloadUrl);
        bottomLeftSwitch = true; // Auto-enable switch
        _isUploading = false;
      });

      _showSnackBar('✅ Image added successfully!');
    } catch (e) {
      setState(() => _isUploading = false);
      _showSnackBar('❌ Error uploading image: $e');
    }
  }

  /// Remove image from bottom left list
  Future<void> _removeBottomLeftImage(int index) async {
    final String imageUrl = bottomLeftImages[index];

    final confirm = await _showConfirmDialog(
      'Delete Image',
      'Are you sure you want to delete this image?',
    );
    if (!confirm) return;

    try {
      // Delete from Firebase Storage
      try {
        final Reference oldRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await oldRef.delete();
        print('✓ Image deleted from storage');
      } catch (e) {
        print('⚠ Could not delete image from storage: $e');
      }

      // Remove from list
      setState(() {
        bottomLeftImages.removeAt(index);
        if (bottomLeftImages.isEmpty) {
          bottomLeftSwitch = false; // Auto-disable switch
        }
      });

      _showSnackBar('Image deleted');
    } catch (e) {
      _showSnackBar('Error deleting image: $e');
    }
  }

  /// Pick and upload image to Firebase Storage
  Future<void> _pickAndUploadImage(
    TextEditingController controller,
    String storagePath,
  ) async {
    try {
      // Pick image
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isUploading = true);
      _showSnackBar('Uploading image...');

      // Delete old image if exists
      if (controller.text.isNotEmpty) {
        try {
          final Reference oldRef = FirebaseStorage.instance.refFromURL(
            controller.text,
          );
          await oldRef.delete();
          print('✓ Old image deleted');
        } catch (e) {
          print('⚠ Could not delete old image: $e');
          // Continue with upload even if delete fails
        }
      }

      // Use consistent filename (just "image" + extension)
      final String extension = image.name.split('.').last.toLowerCase();
      final String fileName = 'image.$extension';
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child(storagePath)
          .child(fileName);

      // Compress and upload file
      final File file = File(image.path);
      _showSnackBar('Compressing image...');
      final File? compressedFile = await _compressImage(file);

      if (compressedFile == null) {
        setState(() => _isUploading = false);
        _showSnackBar('❌ Error compressing image');
        return;
      }

      _showSnackBar('Uploading compressed image...');
      final UploadTask uploadTask = storageRef.putFile(compressedFile);

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      // Update controller with URL
      controller.text = downloadUrl;

      // Auto-enable the switch for this image
      _updateSwitchForImage(controller, true);

      setState(() => _isUploading = false);
      _showSnackBar('✅ Image uploaded successfully!');
    } catch (e) {
      setState(() => _isUploading = false);
      _showSnackBar('❌ Error uploading image: $e');
    }
  }

  /// Initialize Firebase with default data
  Future<void> _initializeDefaultData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Initialize Default Data'),
        content: const Text(
          'This will initialize Firebase with default empty values. '
          'Existing data will be overwritten. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Initialize'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        _showSnackBar('Initializing data...');
        await FirebaseInitData.initializeAllData();
        await loadAllData(); // Reload data after initialization
        _showSnackBar('✅ Default data initialized successfully!');
      } catch (e) {
        _showSnackBar('❌ Error: $e');
      }
    }
  }

  /// Initialize Firebase with sample data
  Future<void> _initializeSampleData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Initialize Sample Data'),
        content: const Text(
          'This will initialize Firebase with sample Telugu content. '
          'Existing data will be overwritten. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Initialize'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        _showSnackBar('Initializing sample data...');
        await FirebaseInitData.initializeSampleData();
        await loadAllData(); // Reload data after initialization
        _showSnackBar('✅ Sample data initialized successfully!');
      } catch (e) {
        _showSnackBar('❌ Error: $e');
      }
    }
  }

  /// Check data status
  Future<void> _checkDataStatus() async {
    try {
      final status = await FirebaseInitData.getDataStatus();
      final buffer = StringBuffer('Firebase Data Status:\n\n');

      status.forEach((key, exists) {
        buffer.writeln('$key: ${exists ? "✅ Exists" : "❌ Missing"}');
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Data Status'),
          content: Text(buffer.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnackBar('❌ Error checking status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return TvRemoteNavigationScope(
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Admin Dashboard"),
            backgroundColor: Colors.blue,
            actions: [
              IconButton(
                autofocus: true,
                icon: const Icon(Icons.logout),
                tooltip: 'Logout',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.remove('admin_logged_in');
                            if (!context.mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const AdminLoginScreen(),
                              ),
                              (route) => false,
                            );
                          },
                          child: const Text(
                            'Logout',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                tooltip: 'Options',
                onSelected: (value) {
                  switch (value) {
                    case 'init_default':
                      _initializeDefaultData();
                      break;
                    case 'init_sample':
                      _initializeSampleData();
                      break;
                    case 'check_status':
                      _checkDataStatus();
                      break;
                    case 'reload':
                      loadAllData();
                      _showSnackBar('Data reloaded');
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'init_default',
                    child: Row(
                      children: [
                        Icon(Icons.restart_alt, size: 20),
                        SizedBox(width: 8),
                        Text('Initialize Default Data'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'init_sample',
                    child: Row(
                      children: [
                        Icon(Icons.data_object, size: 20),
                        SizedBox(width: 8),
                        Text('Initialize Sample Data'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'check_status',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 20),
                        SizedBox(width: 8),
                        Text('Check Data Status'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'reload',
                    child: Row(
                      children: [
                        Icon(Icons.refresh, size: 20),
                        SizedBox(width: 8),
                        Text('Reload All Data'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(icon: Icon(Icons.toggle_on), text: "Switches"),
                Tab(icon: Icon(Icons.image), text: "Images"),
                Tab(icon: Icon(Icons.text_fields), text: "Ticker"),
                Tab(icon: Icon(Icons.video_library), text: "Video"),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildAppSwitchesTab(),
              _buildImagesTab(),
              _buildTickerTab(),
              _buildVideoTab(),
            ],
          ),
        ),
      ),
    );
  }

  /// APP SWITCHES TAB
  Widget _buildAppSwitchesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Image Visibility Switches",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Switches auto-update when you upload or clear images",
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile("Top Left", topLeftSwitch, (val) {
            setState(() => topLeftSwitch = val);
          }),
          _buildSwitchTile("Top Right", topRightSwitch, (val) {
            setState(() => topRightSwitch = val);
          }),
          _buildSwitchTile("Bottom Left", bottomLeftSwitch, (val) {
            setState(() => bottomLeftSwitch = val);
          }),
          _buildSwitchTile("Bottom Right", bottomRightSwitch, (val) {
            setState(() => bottomRightSwitch = val);
          }),
          _buildSwitchTile("Very Bottom (Banner)", veryBottomSwitch, (val) {
            setState(() => veryBottomSwitch = val);
          }),
          _buildSwitchTile("Date/Time Sidebar", dateTimeSwitch, (val) {
            setState(() => dateTimeSwitch = val);
          }),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: updateAppSwitches,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
              ),
              child: const Text(
                "Update Switches",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue,
      ),
    );
  }

  /// IMAGES TAB
  Widget _buildImagesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Image URLs",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "You can either upload images or paste image URLs directly",
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildImageField(
            "Top Left Image",
            topLeftImageController,
            "images/top_left",
          ),
          _buildTopRightImagesSection(),
          const SizedBox(height: 12),
          // Top Right Image Dimensions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.aspect_ratio, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Top Right Image Dimensions",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: topRightWidthController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: "Width",
                          hintText: "120.0",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.width_full),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: topRightHeightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: "Height",
                          hintText: "70.0",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.height),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Logo Dimensions (for other uses)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.photo_size_select_small,
                      color: Colors.purple,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Logo Dimensions",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: logoWidthController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: "Width",
                          hintText: "120.0",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.width_full),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: logoHeightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: "Height",
                          hintText: "70.0",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.height),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildBottomLeftImagesSection(),
          _buildImageField(
            "Bottom Right Image",
            bottomRightImageController,
            "images/bottom_right",
          ),
          _buildVeryBottomImagesSection(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: updateImages,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
              ),
              child: const Text(
                "Update Images",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// TICKER TAB
  Widget _buildTickerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ticker Management",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Manage 3 types of tickers: Advertisement, Breaking News, and Updates",
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Advertisement Ticker Section
          _buildTickerSection(
            title: "Advertisement",
            controller: advertisementController,
            switchValue: advertisementSwitch,
            onSwitchChanged: (val) {
              setState(() => advertisementSwitch = val);
            },
            hint: "Enter advertisement text",
            icon: Icons.campaign,
            color: Colors.orange,
            imageController: advertisementLabelImageController,
            imageStoragePath: 'news/ticker_labels/advertisement',
          ),
          const SizedBox(height: 20),

          // Breaking News Ticker Section
          _buildTickerSection(
            title: "Breaking News",
            controller: breakingNewsController,
            switchValue: breakingNewsSwitch,
            onSwitchChanged: (val) {
              setState(() => breakingNewsSwitch = val);
            },
            hint:
                "Heavy rain in Hyderabad | Traffic alert | Schools closed today",
            icon: Icons.newspaper,
            color: Colors.red,
            imageController: breakingNewsLabelImageController,
            imageStoragePath: 'news/ticker_labels/breaking_news',
          ),
          const SizedBox(height: 20),

          // Updates Ticker Section
          _buildTickerSection(
            title: "Updates",
            controller: updatesController,
            switchValue: updatesSwitch,
            onSwitchChanged: (val) {
              setState(() => updatesSwitch = val);
            },
            hint: "General updates and information",
            icon: Icons.update,
            color: Colors.green,
            imageController: updatesLabelImageController,
            imageStoragePath: 'news/ticker_labels/updates',
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: updateTickers,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
              ),
              child: const Text(
                "Update All Tickers",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build individual ticker section
  Widget _buildTickerSection({
    required String title,
    required TextEditingController controller,
    required bool switchValue,
    required Function(bool) onSwitchChanged,
    required String hint,
    required IconData icon,
    required Color color,
    TextEditingController? imageController,
    String? imageStoragePath,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              title: Text("Enable $title"),
              value: switchValue,
              onChanged: onSwitchChanged,
              activeColor: color,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "$title Text",
              hintText: hint,
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          // Add image upload section if imageController is provided
          if (imageController != null && imageStoragePath != null) ...[
            const SizedBox(height: 12),
            Text(
              "$title Label Image",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      hintText: 'Upload label image',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _isUploading
                      ? null
                      : () => _pickAndUploadImage(
                          imageController,
                          imageStoragePath,
                        ),
                  icon: _isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.upload_file, size: 20),
                  label: const Text('Upload'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    backgroundColor: color,
                  ),
                ),
              ],
            ),
            if (imageController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: GestureDetector(
                  onTap: () => _showFullImage(imageController.text),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      imageController.text,
                      height: 80,
                      width: 120,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 80,
                          width: 120,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 80,
                          width: 120,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.error, color: Colors.red),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// VIDEO TAB
  Widget _buildVideoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "YouTube Video",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "📺 How to Add a Video:",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "1. Open YouTube and find your video",
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Text(
                  "2. Copy either the URL or the 11-character video ID",
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Text(
                  "3. Paste it below and click 'Preview Video'",
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Text(
                  "4. If it looks good, click 'Save Video'",
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            "Enter YouTube URL or Video ID",
            videoController,
            hint: "Examples: https://youtu.be/iFeShXO_Uyo or iFeShXO_Uyo",
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _previewVideo,
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text("Preview Video"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(14),
                    backgroundColor: Colors.green,
                  ),
                ),
              ),
              if (_showVideoPreview && _extractedVideoId != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showVideoPreview = false;
                        _previewController?.close();
                        _previewController = null;
                      });
                    },
                    icon: const Icon(Icons.close),
                    label: const Text("Hide Preview"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(14),
                      backgroundColor: Colors.grey,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (_extractedVideoId != null && _showVideoPreview) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "✅ Video found: $_extractedVideoId",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: YoutubePlayer(
                      key: ValueKey(_extractedVideoId),
                      controller: _previewController!,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: updateVideo,
              icon: const Icon(Icons.save, size: 20),
              label: const Text(
                "💾 Save Video to News Screen",
                style: TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build individual text section with switches
  Widget _buildTextSection({
    required String title,
    required TextEditingController controller,
    required bool textSwitch,
    required bool logoSwitch,
    required Function(bool) onTextSwitchChanged,
    required Function(bool) onLogoSwitchChanged,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.text_fields, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text("Show $title"),
                  value: textSwitch,
                  onChanged: onTextSwitchChanged,
                  activeColor: color,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text("Show $title Logo"),
                  value: logoSwitch,
                  onChanged: onLogoSwitchChanged,
                  activeColor: color,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "$title Content",
              hintText: "Enter text content (supports Telugu/Unicode)",
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.all(12),
        ),
      ),
    );
  }

  /// Build Image Field with Upload Button
  Widget _buildImageField(
    String label,
    TextEditingController controller,
    String storagePath,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Paste URL or upload image',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _isUploading
                    ? null
                    : () => _pickAndUploadImage(controller, storagePath),
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.upload_file),
                label: const Text('Upload'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          ),
          if (controller.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showFullImage(controller.text),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        controller.text,
                        height: 100,
                        width: 150,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 100,
                            width: 150,
                            color: Colors.grey.shade200,
                            child: Center(
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          height: 100,
                          width: 150,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.broken_image, size: 40),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        controller.clear();
                        _updateSwitchForImage(controller, false);
                      });
                      _showSnackBar('Image cleared');
                    },
                    tooltip: 'Clear image',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Add image to top right list
  Future<void> _addTopRightImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isUploading = true);
      _showSnackBar('Uploading image...');

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = image.name.split('.').last.toLowerCase();
      final String fileName = 'image_$timestamp.$extension';
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('images/top_right')
          .child(fileName);

      final File file = File(image.path);
      _showSnackBar('Compressing image...');
      final File? compressedFile = await _compressImage(file);

      if (compressedFile == null) {
        setState(() => _isUploading = false);
        _showSnackBar('❌ Error compressing image');
        return;
      }

      _showSnackBar('Uploading compressed image...');
      final UploadTask uploadTask = storageRef.putFile(compressedFile);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        topRightImages.add(downloadUrl);
        topRightSwitch = true;
        _isUploading = false;
      });

      _showSnackBar('✅ Image added successfully!');
    } catch (e) {
      setState(() => _isUploading = false);
      _showSnackBar('❌ Error uploading image: $e');
    }
  }

  /// Remove image from top right list
  Future<void> _removeTopRightImage(int index) async {
    final String imageUrl = topRightImages[index];

    final confirm = await _showConfirmDialog(
      'Delete Image',
      'Are you sure you want to delete this image?',
    );
    if (!confirm) return;

    try {
      try {
        final Reference oldRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await oldRef.delete();
        print('✓ Image deleted from storage');
      } catch (e) {
        print('⚠ Could not delete image from storage: $e');
      }

      setState(() {
        topRightImages.removeAt(index);
        if (topRightImages.isEmpty) {
          topRightSwitch = false;
        }
      });

      _showSnackBar('Image deleted');
    } catch (e) {
      _showSnackBar('Error deleting image: $e');
    }
  }

  /// Build Top Right Images Section (Multiple Images)
  Widget _buildTopRightImagesSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Top Right Images (Multiple)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _addTopRightImage,
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.add_photo_alternate),
                label: const Text('Add Image'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (topRightImages.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Text(
                  'No images added yet. Click "Add Image" to upload.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topRightImages.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  return ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: GestureDetector(
                      onTap: () => _showFullImage(topRightImages[index]),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          topRightImages[index],
                          height: 60,
                          width: 80,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 60,
                              width: 80,
                              color: Colors.grey.shade200,
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            height: 60,
                            width: 80,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.broken_image, size: 30),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      'Image ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      topRightImages[index].length > 50
                          ? '${topRightImages[index].substring(0, 50)}...'
                          : topRightImages[index],
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeTopRightImage(index),
                      tooltip: 'Delete',
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Total: ${topRightImages.length} image(s)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Build Bottom Left Images Section (Multiple Images)
  Widget _buildBottomLeftImagesSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Bottom Left Images (Multiple)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _addBottomLeftImage,
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.add_photo_alternate),
                label: const Text('Add Image'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bottomLeftImages.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Text(
                  'No images added yet. Click "Add Image" to upload.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: bottomLeftImages.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  return ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: GestureDetector(
                      onTap: () => _showFullImage(bottomLeftImages[index]),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          bottomLeftImages[index],
                          height: 60,
                          width: 80,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 60,
                              width: 80,
                              color: Colors.grey.shade200,
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            height: 60,
                            width: 80,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.broken_image, size: 30),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      'Image ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      bottomLeftImages[index].length > 50
                          ? '${bottomLeftImages[index].substring(0, 50)}...'
                          : bottomLeftImages[index],
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeBottomLeftImage(index),
                      tooltip: 'Delete',
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Total: ${bottomLeftImages.length} image(s)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Add image to very bottom list
  Future<void> _addVeryBottomImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => _isUploading = true);
      _showSnackBar('Uploading image...');

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = image.name.split('.').last.toLowerCase();
      final String fileName = 'image_$timestamp.$extension';
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('images/very_bottom')
          .child(fileName);

      final File file = File(image.path);
      _showSnackBar('Compressing image...');
      final File? compressedFile = await _compressImage(file);

      if (compressedFile == null) {
        setState(() => _isUploading = false);
        _showSnackBar('❌ Error compressing image');
        return;
      }

      _showSnackBar('Uploading compressed image...');
      final UploadTask uploadTask = storageRef.putFile(compressedFile);

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        veryBottomImages.add(downloadUrl);
        veryBottomSwitch = true;
        _isUploading = false;
      });

      _showSnackBar('✅ Image added successfully!');
    } catch (e) {
      setState(() => _isUploading = false);
      _showSnackBar('❌ Error uploading image: $e');
    }
  }

  /// Remove image from very bottom list
  Future<void> _removeVeryBottomImage(int index) async {
    final String imageUrl = veryBottomImages[index];

    final confirm = await _showConfirmDialog(
      'Delete Image',
      'Are you sure you want to delete this image?',
    );
    if (!confirm) return;

    try {
      try {
        final Reference oldRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await oldRef.delete();
        print('✓ Image deleted from storage');
      } catch (e) {
        print('⚠ Could not delete image from storage: $e');
      }

      setState(() {
        veryBottomImages.removeAt(index);
        if (veryBottomImages.isEmpty) {
          veryBottomSwitch = false;
        }
      });

      _showSnackBar('Image deleted');
    } catch (e) {
      _showSnackBar('Error deleting image: $e');
    }
  }

  /// Build Very Bottom Images Section (Multiple Images)
  Widget _buildVeryBottomImagesSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Very Bottom (Center Banner)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _addVeryBottomImage,
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.add_photo_alternate),
                label: const Text('Add Image'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (veryBottomImages.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Text(
                  'No images added yet. Click "Add Image" to upload.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: veryBottomImages.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  return ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: GestureDetector(
                      onTap: () => _showFullImage(veryBottomImages[index]),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          veryBottomImages[index],
                          height: 60,
                          width: 80,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 60,
                              width: 80,
                              color: Colors.grey.shade200,
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            height: 60,
                            width: 80,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.broken_image, size: 30),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      'Image ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      veryBottomImages[index].length > 50
                          ? '${veryBottomImages[index].substring(0, 50)}...'
                          : veryBottomImages[index],
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeVeryBottomImage(index),
                      tooltip: 'Delete',
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Total: ${veryBottomImages.length} image(s)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
