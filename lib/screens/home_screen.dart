import 'package:flutter/material.dart';
import 'package:karakter_aynasi_mobil/screens/analysis_screen.dart';
import 'package:karakter_aynasi_mobil/screens/history_screen.dart';
import 'package:karakter_aynasi_mobil/screens/login_screen.dart';
import 'package:karakter_aynasi_mobil/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  // DÜZELTME: Yapıcı (constructor) modern 'super.key' sözdizimini kullanacak şekilde güncellendi.
  const HomeScreen({super.key});

  @override
  // DÜZELTME: Döndürülen State sınıfı public yapıldı.
  State<HomeScreen> createState() => HomeScreenState();
}

// DÜZELTME: Sınıf adı public yapıldı (başındaki '_' kaldırıldı).
class HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final ApiService _apiService = ApiService();

  static const List<Widget> _widgetOptions = <Widget>[
    AnalysisScreen(),
    HistoryScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    try {
      await _apiService.logout();
      
      // DÜZELTME: Asenkron işlem sonrası BuildContext'in hala geçerli olup olmadığını kontrol et.
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } catch (e) {
      // DÜZELTME: Asenkron işlem sonrası BuildContext'in hala geçerli olup olmadığını kontrol et.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Çıkış yapılamadı: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karakter Aynası'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Analiz Yap',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Geçmişim',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
