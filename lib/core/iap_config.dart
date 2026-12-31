import 'package:flutter/foundation.dart';

/// What this app sells: Pro, as weekly, monthly, yearly or lifetime,
/// with yearly/lifetime discount products for the welcome offer.
/// Free keeps 15 sources, all eight styles and the library; Pro removes
/// the ads and lifts the source limit.
///
/// The RevenueCat SDK key comes from the build (RC_ANDROID_KEY / RC_IOS_KEY,
/// the same defines the rest of the fleet uses). No key in this file: an
/// empty key leaves billing unconfigured, which fails closed.
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';

  /// Fleet naming: `pro_<period>` on Google Play, and the same id behind the
  /// bundle prefix on the App Store. Billing matches either shape.
  static const String weekly = 'pro_weekly';
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String lifetime = 'pro_lifetime';
  static const String yearlyDiscount = 'pro_yearly_discount';
  static const String lifetimeDiscount = 'pro_lifetime_discount';
  static const List<String> productIds = [weekly, monthly, yearly, lifetime];
  static const List<String> discountProductIds = [
    yearlyDiscount,
    lifetimeDiscount,
  ];

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY', defaultValue: 'goog_vrLFvggudMnEOeJBAUGJBsCtLHu');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY', defaultValue: 'appl_XsPJURvDdsAPvEYHHCPOrZElajS');

  static String get revenueCatApiKeyAndroid => _androidDefine.trim();
  static String get revenueCatApiKeyIos => _iosDefine.trim();

  static String get revenueCatApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? revenueCatApiKeyIos
      : revenueCatApiKeyAndroid;
}
