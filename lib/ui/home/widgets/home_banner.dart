import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/ads/ad_banner.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';

/// The banner under the navigation bar, the same one on both tabs, with a gap so that no tap on the bar lands on the
/// ad. It takes no space without an ad.
class HomeBanner extends StatelessWidget {
  const HomeBanner({required this.maxHeight, super.key});

  /// How high the banner may be so that home still fits on the screen without scrolling.
  final double maxHeight;

  @override
  Widget build(BuildContext context) => BlocSelector<HomeCubit, HomeState, String?>(
    selector: (s) => s.banner,
    builder: (context, unit) => unit == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AdBanner(
              key: ValueKey(unit),
              unitId: unit,
              maxHeight: maxHeight,
              onPaid: context.read<HomeCubit>().bannerPaid,
            ),
          ),
  );
}
