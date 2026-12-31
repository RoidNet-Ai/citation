import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Owner rules guard: double-back, 5 ad formats, discount products,
/// Latin digits, no Turkish number in lib, restore purchases.
void main() {
  test('owner rules are wired', () {
    String all(String dir) => Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    final lib = all('lib');
    expect(lib, contains('PopScope'));
    expect(lib, contains('Press back again to exit'));
    expect(lib, contains('اضغط مرة ثانية للخروج'));
    expect(lib, contains('pro_weekly'));
    expect(lib, contains('pro_monthly'));
    expect(lib, contains('pro_yearly'));
    expect(lib, contains('pro_lifetime'));
    expect(lib, contains('pro_yearly_discount'));
    expect(lib, contains('pro_lifetime_discount'));
    expect(lib, contains('Restore purchases'));
    expect(lib, contains('استعادة المشتريات'));
    expect(lib, isNot(contains('905510185488')));
    expect(lib, isNot(matches(RegExp(r'[\u0660-\u0669]'))));
    for (final f in [
      'lib/core/ads/fullscreen_ads.dart',
      'lib/core/ads/rewarded_ad.dart',
      'lib/core/ads/native_ad_card.dart',
    ]) {
      expect(File(f).existsSync(), isTrue, reason: f);
    }
    expect(lib, contains('InterstitialAd'));
    expect(lib, contains('AppOpenAd'));
    expect(lib, contains('RewardedAd'));
    expect(lib, contains('NativeAd'));
    expect(lib, contains('BannerAd'));
    expect(lib, contains('nonPersonalizedAds: true'));
    final factory = File(
            'android/app/src/main/kotlin/com/roidnet/citation/ListTileNativeAdFactory.kt')
        .readAsStringSync();
    expect(factory, contains('MediaView'));
    expect(factory, contains('mediaContent'));
  });
}
