import 'dart:async'; // DÜZELTME: 'dart.async' -> 'dart:async' olarak düzeltildi.
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<ProductDetails> _products = [];
  bool _isAvailable = false;
  bool _isLoading = true;
  String? _errorMessage;

  final Set<String> _kProductIds = {'credit_1', 'credit_5', 'credit_10'};

  @override
  void initState() {
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen((purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      // handle error here.
    });
    initStoreInfo();
    super.initState();
  }

  Future<void> initStoreInfo() async {
    final bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      setState(() {
        _isAvailable = isAvailable;
        _products = [];
        _isLoading = false;
        _errorMessage = 'Mağaza şu anda kullanılamıyor.';
      });
      return;
    }

    final ProductDetailsResponse productDetailResponse =
        await _inAppPurchase.queryProductDetails(_kProductIds);
    if (productDetailResponse.error != null) {
      setState(() {
        _errorMessage = productDetailResponse.error!.message;
        _products = productDetailResponse.productDetails;
        _isLoading = false;
      });
      return;
    }

    if (productDetailResponse.productDetails.isEmpty) {
      setState(() {
        _errorMessage = 'Satın alınacak ürün bulunamadı.';
        _products = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _products = productDetailResponse.productDetails;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Handle pending state
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          // Handle error
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          _verifyPurchase(purchaseDetails);
        }
        if (purchaseDetails.pendingCompletePurchase) {
          _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // TODO: Gerçek satın alma implementasyonu için receipt ve platform bilgisi gerekli
    // Bu kısım platforma özel kod gerektirebilir ve ApiService'e bağlanmalıdır.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kredi Mağazası')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text('Hata: $_errorMessage'))
              : !_isAvailable
                  ? const Center(child: Text('Mağaza kullanılamıyor.'))
                  : ListView.builder(
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        final product = _products[index];
                        return Card(
                          margin: const EdgeInsets.all(8.0),
                          child: ListTile(
                            leading: const Icon(Icons.monetization_on_outlined, size: 40, color: Colors.amber),
                            title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(product.description),
                            trailing: ElevatedButton(
                              onPressed: () {
                                final PurchaseParam purchaseParam =
                                    PurchaseParam(productDetails: product);
                                _inAppPurchase.buyConsumable(
                                    purchaseParam: purchaseParam);
                              },
                              child: Text(product.price),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}