import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/news_screen.dart';
import 'package:flutter_application_1/utils/tv_remote_navigation.dart';

/// User App Entry Point
/// This build is for end users - displays news content only
/// No admin permissions required
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // 🔒 Force landscape orientation for the entire app
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Hide system UI for full-screen experience
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const UserApp());
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spandana Media Telugu',
      debugShowCheckedModeBanner: false,
      home: const TvRemoteNavigationScope(child: NewsScreen()),
    );
  }
}
