import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../core/constants/constants.dart';
import '../services/api_service.dart';
import 'analysis_detail_screen.dart';
import 'store_screen.dart';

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

  bool _isLoading = true;
  int _userCredits = 0;
  int? _userId;

  RewardedAd? _rewardedAd;
  final String _rewardedAdUnitId = Platform.isAndroid ? rewardedAdUnitIdAndroid : rewardedAdUnitIdIOS;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  Future<void> _fetchUserProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final profile = await _apiService.getUserProfile();
      if (mounted) {
        setState(() {
          _userCredits = profile['credits'] ?? 0;
          _userId = profile['id'];
        });
      }
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage(int photoNumber) async {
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
      try {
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
      } catch (e) {
        _showSnackBar('Resim seçilirken bir hata oluştu: $e', isError: true);
      }
    }
  }

  void _loadAndShowRewardedAd() {
    if (_isLoading || _userId == null) {
      _showSnackBar('Kullanıcı bilgileri yüklenemedi, lütfen tekrar deneyin.', isError: true);
      return;
    }
    setState(() => _isLoading = true);

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          
          // DÜZELTME: SSV ayarları, reklam yüklendikten SONRA bu metot ile yapılır.
          _rewardedAd!.setServerSideOptions(ServerSideVerificationOptions(
            userId: _userId.toString(),
            customData: _userId.toString(),
          ));

          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (mounted) setState(() => _isLoading = false);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (mounted) {
                setState(() => _isLoading = false);
                _showSnackBar('Reklam gösterilemedi.', isError: true);
              }
            },
          );
          _rewardedAd!.show(
            onUserEarnedReward: (ad, reward) {
              _pollForCreditUpdate();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          if (mounted) {
            setState(() => _isLoading = false);
            _showSnackBar('Reklam yüklenemedi. İnternet bağlantınızı kontrol edin.', isError: true);
          }
        },
      ),
    );
  }

  Future<void> _pollForCreditUpdate() async {
    int attempts = 0;
    const maxAttempts = 5;
    final initialCredits = _userCredits;

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      attempts++;
      if (!mounted) {
        timer.cancel();
        return;
      }
      try {
        final profile = await _apiService.getUserProfile();
        final newCredits = profile['credits'] ?? initialCredits;

        if (newCredits > initialCredits) {
          timer.cancel();
          setState(() {
            _userCredits = newCredits;
            _isLoading = false;
          });
          _showSnackBar('1 Kredi kazandınız!');
        } else if (attempts >= maxAttempts) {
          timer.cancel();
          setState(() => _isLoading = false);
          _showSnackBar('Kredi güncellenmedi. Lütfen daha sonra tekrar kontrol edin.', isError: true);
        }
      } catch (e) {
        if (attempts >= maxAttempts) {
          timer.cancel();
          setState(() => _isLoading = false);
          _showSnackBar('Profil bilgisi alınamadı.', isError: true);
        }
      }
    });
  }

  Future<void> _performAnalysis() async {
    if (_image1 == null || _image2 == null) {
      _showSnackBar('Lütfen önce iki fotoğraf seçin.', isError: true);
      return;
    }
    if (_userCredits < 1) {
      _showSnackBar('Yetersiz kredi. Lütfen reklam izleyin veya kredi satın alın.', isError: true);
      _presentAnalysisOptions();
      return;
    }
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.analyzeImages(_image1!, _image2!);
      await _fetchUserProfile();
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalysisDetailScreen(analysis: result['analysis']),
          ),
        );
      }
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _presentAnalysisOptions() {
    if (_image1 == null || _image2 == null) {
      _showSnackBar('Lütfen önce iki fotoğraf seçin.', isError: true);
      return;
    }
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nasıl Analiz Edilsin?'),
          content: Text(_userCredits > 0
              ? 'Analizi başlatmak için 1 krediniz kullanılacak.'
              : 'Analiz için yeterli krediniz bulunmuyor.'),
          actions: [
            if (_userCredits > 0)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _performAnalysis();
                },
                child: Text('1 Kredi Kullan (Kalan: $_userCredits)'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _loadAndShowRewardedAd();
              },
              child: const Text('Reklam İzle (Ücretsiz Kredi Kazan)'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).primaryColor),
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreScreen()))
                    .then((_) => _fetchUserProfile());
              },
              child: const Text('Kredi Satın Al'),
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
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Chip(
                avatar: Icon(Icons.monetization_on, color: Colors.orange.shade800, size: 18),
                label: Text('$_userCredits Kredi', style: const TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor: Colors.orange.shade100,
              ),
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: SpinKitFadingCircle(color: Colors.deepPurple, size: 50.0))
          : RefreshIndicator(
              onRefresh: _fetchUserProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPhotoPicker(1, _image1, "Önden Fotoğraf"),
                        const SizedBox(width: 16),
                        _buildPhotoPicker(2, _image2, "Yandan Fotoğraf"),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.auto_awesome),
                      onPressed: _isLoading ? null : _presentAnalysisOptions,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      label: const Text('Analiz Et'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoPicker(int number, XFile? photo, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _pickImage(number),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                image: photo != null
                    ? DecorationImage(image: FileImage(File(photo.path)), fit: BoxFit.cover)
                    : null,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: photo == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, size: 40, color: Theme.of(context).colorScheme.secondary),
                            const SizedBox(height: 8),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}