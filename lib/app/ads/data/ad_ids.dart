import 'dart:io';

/// Ad unit IDs from `config/env.json` (`--dart-define-from-file`). Without the file, Google's test IDs
/// are used. Real IDs are never committed; the AdMob app ID goes into the manifest from the same file
/// (android/app/build.gradle.kts).
class AdIds {
  const AdIds._();

  static const String _rewarded = String.fromEnvironment('ADMOB_REWARDED_ID');
  static const String _interstitial = String.fromEnvironment('ADMOB_INTERSTITIAL_ID');
  static const String _banner = String.fromEnvironment('ADMOB_BANNER_ID');

  // Google's test units (https://developers.google.com/admob/android/test-ads, .../ios/test-ads)
  static String get rewarded => _rewarded.isNotEmpty
      ? _rewarded
      : (Platform.isIOS ? 'ca-app-pub-3940256099942544/1712485313' : 'ca-app-pub-3940256099942544/5224354917');

  static String get interstitial => _interstitial.isNotEmpty
      ? _interstitial
      : (Platform.isIOS ? 'ca-app-pub-3940256099942544/4411468910' : 'ca-app-pub-3940256099942544/1033173712');

  static String get banner => _banner.isNotEmpty
      ? _banner
      : (Platform.isIOS ? 'ca-app-pub-3940256099942544/2435281174' : 'ca-app-pub-3940256099942544/9214589741');
}
