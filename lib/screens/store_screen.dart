import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'dart:io';
import '../services/api_service.dart';

// DÜZELTME: Ürün kimlikleri, yeni kredi paketlerine göre güncellendi.
const Set<String> _kProductIds = <String>{'credit_1', 'credit_5', 'credit_10'};

// YENİ EKLENDİ: Her ürün için ikon ve açıklama gibi ek bilgileri tutan bir harita.
const Map<String, dynamic> _productInfo = {
  'credit_1': {
    'icon': Icons.monetization_on_outlined,
    'description': 'Tek bir karakter analizi hakkı.',
    'color': Colors.amber,
  },
  'credit_5': {
    'icon': Icons.account_balance_wallet_outlined,
    'description': 'Beş analiz hakkı ile daha avantajlı.',
    'color': Colors.green,
  },
  'credit_10': {
    'icon': Icons.card_giftcard_rounded,
    'description': 'En popüler paket! On analiz hakkı.',
    'color': Colors.blue,
  },
};


class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => StoreScreenState();
}

class StoreScreenState extends State<StoreScreen> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<ProductDetails> _products = [];
  bool _isAvailable = false;
  bool _isLoading = true;
  bool _isPurchasing = false;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen((purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      debugPrint("Satın alma akışında hata: $error");
    });
    initStoreInfo();
  }

  Future<void> initStoreInfo() async {
    final bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      if (mounted) {
        setState(() {
          _isAvailable = false;
          _products = [];
          _isLoading = false;
        });
      }
      return;
    }

    final ProductDetailsResponse productDetailResponse =
        await _inAppPurchase.queryProductDetails(_kProductIds);

    if (mounted) {
      setState(() {
        _isAvailable = true;
        // Ürünleri belirli bir sıraya göre dizelim (1, 5, 10)
        _products = productDetailResponse.productDetails;
        _products.sort((a, b) => a.id.compareTo(b.id));
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        setState(() {
          _isPurchasing = true;
        });
      } else {
        setState(() {
          _isPurchasing = false;
        });

        if (purchaseDetails.status == PurchaseStatus.error) {
          _handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          _verifyAndCreditPurchase(purchaseDetails);
        }
        
        if (purchaseDetails.pendingCompletePurchase) {
          _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  void _handleError(IAPError error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Satın alma hatası: ${error.message}')),
      );
    }
  }

  Future<void> _verifyAndCreditPurchase(PurchaseDetails purchaseDetails) async {
    try {
      setState(() {
        _isPurchasing = true;
      });

      final String receipt = purchaseDetails.verificationData.serverVerificationData;
      final String platform = Platform.isIOS ? 'apple' : 'google';

      final response = await _apiService.purchaseCredits(
          receipt, platform, purchaseDetails.productID);

      if (!mounted) return;

      if (response.containsKey('new_credit_balance')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Satın alma başarılı! Yeni kredi: ${response['new_credit_balance']}')),
        );
      } else {
        _handleError(IAPError(
            source: purchaseDetails.verificationData.source,
            code: 'backend_error',
            message: response['error'] ?? 'Bilinmeyen sunucu hatası'));
      }
    } catch (e) {
      _handleError(IAPError(
          source: purchaseDetails.verificationData.source,
          code: 'network_error', 
          message: e.toString()));
    } finally {
      if (mounted) {
        setState(() {
          _isPurchasing = false;
        });
      }
    }
  }

  Widget _buildProductCard(ProductDetails productDetails) {
    final info = _productInfo[productDetails.id] ?? {};
    final IconData icon = info['icon'] ?? Icons.help_outline;
    final String description = info['description'] ?? productDetails.description;
    final Color color = info['color'] ?? Colors.grey;

    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 15),
            Text(
              productDetails.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              onPressed: _isPurchasing ? null : () {
                final PurchaseParam purchaseParam =
                    PurchaseParam(productDetails: productDetails);
                _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
              },
              child: Text(productDetails.price),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kredi Satın Al'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_isAvailable
              ? const Center(child: Text('Mağaza şu anda kullanılamıyor.'))
              : _products.isEmpty
                  ? const Center(child: Text('Satın alınacak ürün bulunamadı.'))
                  : Stack(
                      children: [
                        SingleChildScrollView(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: _products.map((product) => _buildProductCard(product)).toList(),
                          ),
                        ),
                        if (_isPurchasing)
                          Container(
                            color: Colors.black.withAlpha(128),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
