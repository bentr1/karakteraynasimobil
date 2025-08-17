import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/api_service.dart';
import 'analysis_detail_screen.dart';
import 'store_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _image1;
  XFile? _image2;
  final ApiService _apiService = ApiService();

  // Tek bir yükleme durumu değişkeni
  bool _isLoading = false; 
  String? _errorMessage;
  int _userCredits = 0;

  RewardedAd? _rewardedAd;
  final String _rewardedAdUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/5224354917' // Test ID
      : 'ca-app-pub-3940256099942544/1712485313'; // Test ID

  @override
  void initState() {
    super.initState();
    // Ekran açılırken kullanıcı profilini ve kredi bilgisini çek
    _fetchUserProfile();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  Future<void> _fetchUserProfile() async {
    // Kredi bilgisi çekilirken de yükleme ekranı gösterilebilir
    setState(() => _isLoading = true);
    try {
      final profile = await _apiService.getUserProfile();
      if (mounted) {
        setState(() {
          _userCredits = profile['credits'] ?? 0;
          _errorMessage = null; // Başarılı olunca eski hataları temizle
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }
  
  // Resim kaynağını (Kamera/Galeri) seçmek için diyalog gösterir
  Future<void> _showImageSourceDialog(int photoNumber) async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resim Kaynağını Seçin'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.camera_alt),
            label: const Text('Kamera'),
            onPressed: () => Navigator.pop(context, ImageSource.camera),
          ),
          TextButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Galeri'),
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (source != null) {
      _pickImage(photoNumber, source);
    }
  }

  // Seçilen kaynaktan resim alır
  Future<void> _pickImage(int photoNumber, ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        if (photoNumber == 1) {
          _image1 = image;
        } else {
          _image2 = image;
        }
      });
    }
  }

  // ✅ YENİ ve DÜZELTİLMİŞ MANTIK: Ödüllü reklamı yükler ve gösterir
  void _loadAndShowRewardedAd() {
    if (_isLoading) return; // Zaten bir işlem varsa tekrar başlatma

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (mounted) {
                setState(() {
                  _errorMessage = 'Reklam gösterilemedi.';
                  _isLoading = false;
                });
              }
            },
          );
          // Reklam yüklendiğinde GÖSTER
          _rewardedAd!.show(
            onUserEarnedReward: (ad, reward) {
              // Kullanıcı ödülü kazandığında BU FONKSİYONU çağır
              _handleRewardEarned();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Reklam yüklenemedi. İnternet bağlantınızı kontrol edin.';
            });
          }
        },
      ),
    );
  }

  // ✅ YENİ ve DÜZELTİLMİŞ MANTIK: Kullanıcı reklamı izleyip ödülü kazanınca çalışır
  Future<void> _handleRewardEarned() async {
    // Bu noktada _isLoading zaten true olmalı.
    try {
      // 1. ADIM: Sunucuya kredi ekleme isteği gönder
      final bool creditAdded = await _apiService.addCreditByAd();
      
      if (creditAdded && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('1 Kredi kazandınız! Analiz başlatılıyor...'), backgroundColor: Colors.green),
        );
        // Profil bilgisini yenileyerek ekranda kredi sayısını güncelle
        await _fetchUserProfile(); 
        
        // 2. ADIM: Kredi başarıyla eklendiyse, analizi başlat
        await _performAnalysis();
      } else {
        throw Exception('Kredi eklenemedi. Lütfen tekrar deneyin.');
      }
    } catch(e) {
      if(mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false; // Hata durumunda yükleniyor animasyonunu durdur
        });
      }
    }
    // _performAnalysis kendi içinde _isLoading'i false yapacağı için burada tekrar yapmaya gerek yok.
  }

  // ✅ YENİ ve DÜZELTİLMİŞ MANTIK: Analiz işlemini gerçekleştiren ana fonksiyon
  Future<void> _performAnalysis() async {
    if (_image1 == null || _image2 == null) return;
    
    // Yükleme animasyonunu başlat (eğer zaten başlamadıysa)
    if (!_isLoading) setState(() => _isLoading = true);
    _errorMessage = null;

    try {
      final result = await _apiService.analyzeImages(_image1!, _image2!);
      await _fetchUserProfile(); // Analiz sonrası kalan krediyi güncelle
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AnalysisDetailScreen(analysis: result['analysis'])),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Analiz seçeneklerini (Kredi Kullan / Reklam İzle) sunan diyalog
  void _presentAnalysisOptions() {
    if (_image1 == null || _image2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen önce iki fotoğraf seçin.')));
      return;
    }
    
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nasıl Analiz Edilsin?'),
          content: const Text('Lütfen bir analiz yöntemi seçin.'),
          actions: [
            if (_userCredits > 0)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _performAnalysis(); // Doğrudan analiz fonksiyonunu çağır
                },
                child: Text('Kredi Kullan ($_userCredits)'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _loadAndShowRewardedAd(); // Reklam yükleme ve gösterme işlemini başlat
              },
              child: const Text('Reklam İzle (1 Kredi Kazan)'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreScreen()))
                  .then((_) => _fetchUserProfile()); // Mağazadan dönünce krediyi güncelle
              },
              child: const Text('Kredi Yükle'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Yap'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(child: Text('Kredi: $_userCredits')),
          )
        ],
      ),
      body: _isLoading
          ? Center(child: SpinKitFadingCircle(color: Theme.of(context).primaryColor, size: 50.0))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildPhotoPicker(1, _image1),
                      _buildPhotoPicker(2, _image2),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _presentAnalysisOptions,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Analiz Et'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPhotoPicker(int number, XFile? photo) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _showImageSourceDialog(number),
        child: Container(
          height: 200,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            image: photo != null ? DecorationImage(image: FileImage(File(photo.path)), fit: BoxFit.cover) : null,
          ),
          child: photo == null
              ? Center(child: Text('Fotoğraf $number Seç', style: TextStyle(color: Colors.grey.shade600)))
              : null,
        ),
      ),
    );
  }
}