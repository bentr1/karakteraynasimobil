import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Reklam SDK'sını başlat
    await MobileAds.instance.initialize();
    
    // Türkçe tarih formatları için intl paketini başlat
    await initializeDateFormatting('tr_TR', null);
  } catch (e) {
    debugPrint('Initialization error: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  runApp(MyApp(token: token));
}

class MyApp extends StatelessWidget {
  final String? token;
  const MyApp({super.key, this.token});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karakter Aynası',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _isUserLoggedIn(token) ? const HomeScreen() : const LoginScreen(),
    );
  }

  bool _isUserLoggedIn(String? token) {
    return token != null && token.isNotEmpty && token != 'null';
  }
}