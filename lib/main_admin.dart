import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/admin_dashbord_screen.dart';
import 'package:flutter_application_1/admin_login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/utils/tv_remote_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // 🔒 Force portrait orientation for admin app
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Normal system UI for admin (show status bar)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('admin_logged_in') ?? false;

  runApp(AdminApp(isLoggedIn: isLoggedIn));
}

class AdminApp extends StatelessWidget {
  final bool isLoggedIn;
  const AdminApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spandana Media Telugu Admin',
      debugShowCheckedModeBanner: false,
      home: TvRemoteNavigationScope(
        child: isLoggedIn ? const AdminDashboard() : const AdminLoginScreen(),
      ),
    );
  }
}
