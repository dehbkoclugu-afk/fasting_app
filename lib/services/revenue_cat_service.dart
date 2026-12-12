import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../core/config/build_config.dart';

/// Result of a purchase attempt, so the UI can tell a user cancel (say
/// nothing) apart from a real failure (show an error).
enum PurchaseOutcome {
  success,
  pending,
  cancelled,
  alreadyOwned,
  notConfigured,
  failed,
}

/// Result of a restore attempt.
enum RestoreOutcome { success, nothingToRestore, notConfigured, failed }

/// Store boundary used by the subscription state and deterministic tests.
abstract interface class SubscriptionStore {
  bool get isConfigured;
  Future<void> initialize();
  VoidCallback addPremiumListener(void Function(bool isPremium) listener);
  Future<bool> isPremium();
  Future<List<Package>> getPackages();
  Future<Set<String>> eligibleTrialIds(List<Package> packages);
  Future<PurchaseOutcome> purchasePackage(Package package);
  Future<RestoreOutcome> restorePurchases();
}

class RevenueCatService implements SubscriptionStore {
  static final RevenueCatService _instance = RevenueCatService._();
  RevenueCatService._();
  factory RevenueCatService() => _instance;

  // Entitlement ID configured in RevenueCat dashboard
  static const entitlementId = 'premium';

  bool _initialized = false;

  /// True once the SDK is configured. When false the store cannot be reached
  /// at all (missing API key or a failed configure), so the paywall shows the
  /// "unavailable" state instead of a dead purchase button.
  @override
  bool get isConfigured => _initialized;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    final apiKey = BuildConfig.revenueCatApiKey;
    if (apiKey.isEmpty) {
      debugPrint(
        'RevenueCat disabled: no API key. Pass '
        '${BuildConfig.revenueCatApiKeyName} with --dart-define, or paste the '
        'public SDK key into BuildConfig.',
      );
      return;
    }

    // A throwing configure() used to take the whole app launch down with it,
    // and left the paywall permanently empty. Swallow it and stay retryable:
    // `_initialized` is only set on success, so a later call can try again.
    try {
      await Purchases.configure(PurchasesConfiguration(apiKey));
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }
      _initialized = true;
    } catch (e) {
      debugPrint('RevenueCat configure error: $e');
    }
  }

  bool _hasEntitlement(CustomerInfo info) {
    final isActive = info.entitlements.all[entitlementId]?.isActive ?? false;
    if (!isActive && info.entitlements.active.isNotEmpty) {
      // A completed purchase that unlocks nothing almost always means the
      // products hang off a differently named entitlement in the dashboard.
      debugPrint(
        'RevenueCat: active entitlements are '
        '${info.entitlements.active.keys.toList()}, '
        'but "$entitlementId" was expected.',
      );
    }
    return isActive;
  }

  /// Fires whenever RevenueCat pushes new customer info (renewals, purchases
  /// made on another device, subscription expiry).
  @override
  VoidCallback addPremiumListener(void Function(bool isPremium) listener) {
    if (!_initialized) return () {};
    void onCustomerInfo(CustomerInfo info) => listener(_hasEntitlement(info));
    Purchases.addCustomerInfoUpdateListener(onCustomerInfo);
    return () => Purchases.removeCustomerInfoUpdateListener(onCustomerInfo);
  }

  @override
  Future<bool> isPremium() async {
    if (!_initialized) return false;
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return _hasEntitlement(customerInfo);
    } catch (e) {
      debugPrint('RevenueCat isPremium error: $e');
      rethrow;
    }
  }

  /// All packages that can actually be sold, in display order.
  ///
  /// Falls back to any non-empty offering when no *current* offering is set in
  /// the RevenueCat dashboard — otherwise a dashboard misconfiguration leaves
  /// the paywall with nothing to buy.
  @override
  Future<List<Package>> getPackages() async {
    if (!_initialized) return const [];
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current != null && current.availablePackages.isNotEmpty) {
        return _sorted(current.availablePackages);
      }
      for (final offering in offerings.all.values) {
        if (offering.availablePackages.isNotEmpty) {
          debugPrint(
            'RevenueCat: no current offering, falling back to '
            '"${offering.identifier}".',
          );
          return _sorted(offering.availablePackages);
        }
      }
      debugPrint('RevenueCat: offerings contain no available packages.');
      return const [];
    } catch (e) {
      debugPrint('RevenueCat getPackages error: $e');
      return const [];
    }
  }

  @override
  Future<Set<String>> eligibleTrialIds(List<Package> packages) async {
    if (!_initialized) return const {};
    final products = packages
        .where((p) => p.packageType != PackageType.lifetime)
        .map((p) => p.storeProduct);
    if (defaultTargetPlatform == TargetPlatform.android) {
      return {
        for (final product in products)
          if (product.defaultOption?.freePhase != null) product.identifier,
      };
    }
    if (defaultTargetPlatform != TargetPlatform.iOS) return const {};
    final ids = products
        .where((p) => p.introductoryPrice?.price == 0)
        .map((p) => p.identifier)
        .toSet();
    if (ids.isEmpty) return const {};
    final offers = await Purchases.checkTrialOrIntroductoryPriceEligibility(
      ids.toList(),
    ).timeout(const Duration(seconds: 5));
    return {
      for (final id in ids)
        if (offers[id]?.status ==
            IntroEligibilityStatus.introEligibilityStatusEligible)
          id,
    };
  }

  static const _typeOrder = <PackageType, int>{
    PackageType.weekly: 0,
    PackageType.monthly: 1,
    PackageType.twoMonth: 2,
    PackageType.threeMonth: 3,
    PackageType.sixMonth: 4,
    PackageType.annual: 5,
    PackageType.lifetime: 6,
  };

  /// Shortest duration first, lifetime last. Custom packages keep their
  /// dashboard order after the known ones, sorted by price.
  List<Package> _sorted(List<Package> packages) {
    final sorted = [...packages];
    sorted.sort((a, b) {
      final orderA = _typeOrder[a.packageType] ?? 7;
      final orderB = _typeOrder[b.packageType] ?? 7;
      if (orderA != orderB) return orderA.compareTo(orderB);
      return a.storeProduct.price.compareTo(b.storeProduct.price);
    });
    return sorted;
  }

  @override
  Future<PurchaseOutcome> purchasePackage(Package package) async {
    if (!_initialized) return PurchaseOutcome.notConfigured;
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return _hasEntitlement(result.customerInfo)
          ? PurchaseOutcome.success
          : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      debugPrint('RevenueCat purchase error: $code (${e.message})');
      return switch (code) {
        PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
        PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
        PurchasesErrorCode.productAlreadyPurchasedError ||
        PurchasesErrorCode.receiptAlreadyInUseError =>
          PurchaseOutcome.alreadyOwned,
        _ => PurchaseOutcome.failed,
      };
    } catch (e) {
      debugPrint('RevenueCat purchase error: $e');
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<RestoreOutcome> restorePurchases() async {
    if (!_initialized) return RestoreOutcome.notConfigured;
    try {
      final customerInfo = await Purchases.restorePurchases();
      return _hasEntitlement(customerInfo)
          ? RestoreOutcome.success
          : RestoreOutcome.nothingToRestore;
    } catch (e) {
      debugPrint('RevenueCat restore error: $e');
      return RestoreOutcome.failed;
    }
  }
}
