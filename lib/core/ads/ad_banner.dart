import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// An AdMob banner of [unitId] (Nick, 8.12.): it takes no space until an ad has loaded and stays empty when none
/// loads. Only on menus, never during a ride, and always with a gap to the buttons so a tap cannot land on it by
/// mistake.
class AdBanner extends StatefulWidget {
  const AdBanner({required this.unitId, required this.onPaid, this.adaptive = true, this.maxHeight, super.key});

  final String unitId;

  /// Revenue of one impression in micros, its currency and precision (for Analytics).
  final void Function(int valueMicros, String currency, String precision) onPaid;

  /// The full width it gets (portrait home) or the standard 320 × 50 (the landscape end screen).
  final bool adaptive;

  /// The room the screen has for the banner: an adaptive banner higher than this is not asked for, the standard
  /// 320 × 50 is shown instead, so the banner never pushes the screen's own content away.
  final double? maxHeight;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _started = false;

  Future<void> _load(int width) async {
    AdSize size = AdSize.banner;
    if (widget.adaptive) {
      size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width) ?? AdSize.banner;
      if (!mounted) {
        return;
      }
      final double? room = widget.maxHeight;
      if (room != null && size.height > room) {
        size = AdSize.banner;
      }
    }
    _ad = BannerAd(
      adUnitId: widget.unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) {
            setState(() => _loaded = true);
          }
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
        onPaidEvent: (_, value, precision, currency) => widget.onPaid(value.round(), currency, precision.name),
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (!_started) {
          _started = true;
          // the adaptive size follows the width the banner really gets
          _load(box.maxWidth.isFinite ? box.maxWidth.truncate() : MediaQuery.sizeOf(context).width.truncate());
        }
        final BannerAd? ad = _ad;
        if (!_loaded || ad == null) {
          return const SizedBox.shrink();
        }
        return SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        );
      },
    );
  }
}
