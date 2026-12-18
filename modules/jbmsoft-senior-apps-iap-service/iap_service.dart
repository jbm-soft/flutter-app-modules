import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'storage_service.dart';

class IapService extends ChangeNotifier {
  IapService._();
  static final IapService instance = IapService._();

  static const String lifetimeSku = 'gateball_lifetime_pass';

  bool get _isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');
  bool get _isMobile => !_isFlutterTest && (Platform.isAndroid || Platform.isIOS);

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, ProductDetails> _products = {};
  final Map<String, Completer<bool>> _pendingCompleters = {};
  bool _initialized = false;
  bool _storeAvailable = false;

  bool get isAdFree => StorageService.instance.isAdFree;
  bool get hasPremiumAccess => StorageService.instance.hasPremiumAccess;
  String get displayPrice => _products[lifetimeSku]?.price ?? '₩3,900';

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    if (!_isMobile) return;

    try {
      await _subscription?.cancel();
      _subscription = InAppPurchase.instance.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (_) {
          for (final c in _pendingCompleters.values) {
            if (!c.isCompleted) c.complete(false);
          }
          _pendingCompleters.clear();
        },
      );
    } catch (_) {}

    await loadProducts();
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
  }

  Future<void> loadProducts() async {
    if (!_isMobile) return;
    try {
      _storeAvailable = await InAppPurchase.instance.isAvailable();
      if (!_storeAvailable) return;
      final response = await InAppPurchase.instance.queryProductDetails({lifetimeSku});
      if (response.error != null) return;
      final safeList = List<ProductDetails>.of(response.productDetails);
      for (final item in safeList) {
        _products[item.id] = item;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      final sku = purchase.productID;
      switch (purchase.status) {
        case PurchaseStatus.pending:
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (sku == lifetimeSku) {
            final pid = (purchase.purchaseID != null && purchase.purchaseID!.isNotEmpty)
                ? purchase.purchaseID!
                : '${sku}_${purchase.transactionDate ?? 'restored'}';
            await StorageService.instance.markPurchaseProcessed(pid);
            await StorageService.instance.setAdFree(true);
            notifyListeners();
          }
          if (purchase.pendingCompletePurchase) {
            try {
              await InAppPurchase.instance.completePurchase(purchase);
            } catch (_) {}
          }
          final c = _pendingCompleters.remove(sku);
          if (c != null && !c.isCompleted) c.complete(true);
          break;
        case PurchaseStatus.error:
        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase) {
            try {
              await InAppPurchase.instance.completePurchase(purchase);
            } catch (_) {}
          }
          final c = _pendingCompleters.remove(sku);
          if (c != null && !c.isCompleted) c.complete(false);
          break;
      }
    }
  }

  Future<bool> buyLifetimePass() async {
    if (!_isMobile) {
      if (kReleaseMode) return false;
      await StorageService.instance.setAdFree(true);
      notifyListeners();
      return true;
    }

    try {
      if (!_storeAvailable || _products[lifetimeSku] == null) {
        await loadProducts();
      }
      final details = _products[lifetimeSku];
      if (!_storeAvailable || details == null) return false;

      final completer = Completer<bool>();
      _pendingCompleters[lifetimeSku] = completer;

      final launched = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
      );
      if (!launched) {
        _pendingCompleters.remove(lifetimeSku);
        return false;
      }
      return await completer.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          _pendingCompleters.remove(lifetimeSku);
          return false;
        },
      );
    } catch (_) {
      _pendingCompleters.remove(lifetimeSku);
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    if (!_isMobile) return !kReleaseMode;
    try {
      final available = await InAppPurchase.instance.isAvailable();
      if (!available) return false;
      await InAppPurchase.instance.restorePurchases();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void notifyEntitlementChanged() => notifyListeners();
}
