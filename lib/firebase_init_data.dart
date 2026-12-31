import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/news_config_model.dart';
import 'models/news_media_model.dart';

/// Initialize Firebase with default data
/// Run this once from admin panel to set up initial data
class FirebaseInitData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize all collections with default data
  static Future<void> initializeAllData() async {
    try {
      print('🔥 Starting Firebase initialization...');

      await Future.wait([initConfig(), initMedia()]);

      print('✅ Firebase initialization completed successfully!');
    } catch (e) {
      print('❌ Error initializing Firebase: $e');
      rethrow;
    }
  }

  /// Initialize Config (visibility switches only)
  static Future<void> initConfig() async {
    final config = NewsConfigModel(
      showBottomLeft: false,
      showBottomRight: false,
      showSlider: false,
      showTopLeft: false,
      showTopRight: false,
      showVeryBottom: false,
      showTicker: false,
      showDateTime: false,
    );

    await _firestore.collection('news').doc('config').set(config.toFirestore());
    print('✓ Config initialized (visibility switches)');
  }

  /// Initialize Media (images, video, ticker)
  static Future<void> initMedia() async {
    final media = NewsMediaModel(
      topLeftImage: '',
      topRightImages: [],
      bottomLeftImages: [],
      bottomRightImage: '',
      veryBottomImages: [],
      videoId: 'dQw4w9WgXcQ',
      tickerText:
          'Welcome to Spandana Media Telugu | Breaking News Updates | Stay Tuned for Latest Updates',
      tickerLabelText: 'UPDATES',
    );

    await _firestore.collection('news').doc('media').set(media.toFirestore());
    print('✓ Media initialized (images + video + ticker)');
  }

  /// Sample data for testing with actual content
  static Future<void> initializeSampleData() async {
    try {
      print('🔥 Starting Firebase initialization with sample data...');

      // Config with active switches
      final config = NewsConfigModel(
        showBottomLeft: true,
        showBottomRight: true,
        showSlider: false,
        showTopLeft: true,
        showTopRight: false,
        showVeryBottom: true,
        showTicker: true,
        showDateTime: true,
      );

      await _firestore
          .collection('news')
          .doc('config')
          .set(config.toFirestore());

      // Media with sample video and ticker
      final media = NewsMediaModel(
        topLeftImage: '',
        topRightImages: [],
        bottomLeftImages: [],
        bottomRightImage: '',
        veryBottomImages: [],
        videoId: 'II_m28Bm-iM',
        tickerText:
            'Heavy rain in Hyderabad | Traffic alert on ORR | Schools closed today | COVID cases rising | Stay safe and healthy',
        tickerLabelText: 'UPDATES',
      );

      await _firestore.collection('news').doc('media').set(media.toFirestore());

      print('✅ Sample data initialization completed successfully!');
    } catch (e) {
      print('❌ Error initializing sample data: $e');
      rethrow;
    }
  }

  /// Clear all data (use with caution!)
  static Future<void> clearAllData() async {
    try {
      print('⚠️ Clearing all Firebase data...');

      await Future.wait([
        _firestore.collection('news').doc('config').delete(),
        _firestore.collection('news').doc('media').delete(),
      ]);

      print('✅ All data cleared successfully!');
    } catch (e) {
      print('❌ Error clearing data: $e');
      rethrow;
    }
  }

  /// Update specific field in any document
  static Future<void> updateField({
    required String documentName,
    required String fieldName,
    required dynamic value,
  }) async {
    try {
      await _firestore.collection('news').doc(documentName).update({
        fieldName: value,
      });
      print('✓ Updated $documentName.$fieldName = $value');
    } catch (e) {
      print('❌ Error updating $documentName.$fieldName: $e');
      rethrow;
    }
  }

  /// Batch update multiple fields
  static Future<void> batchUpdate({
    required String documentName,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('news').doc(documentName).update(data);
      print('✓ Batch updated $documentName with ${data.length} fields');
    } catch (e) {
      print('❌ Error batch updating $documentName: $e');
      rethrow;
    }
  }

  /// Check if data exists
  static Future<bool> checkDataExists() async {
    try {
      final docs = await Future.wait([
        _firestore.collection('news').doc('config').get(),
        _firestore.collection('news').doc('media').get(),
      ]);

      return docs.every((doc) => doc.exists);
    } catch (e) {
      print('❌ Error checking data: $e');
      return false;
    }
  }

  /// Get current data status
  static Future<Map<String, bool>> getDataStatus() async {
    try {
      final futures = {
        'config': _firestore.collection('news').doc('config').get(),
        'media': _firestore.collection('news').doc('media').get(),
      };

      final results = await Future.wait(futures.values);
      final status = <String, bool>{};

      int index = 0;
      for (var key in futures.keys) {
        status[key] = results[index].exists;
        index++;
      }

      return status;
    } catch (e) {
      print('❌ Error getting data status: $e');
      return {};
    }
  }
}
