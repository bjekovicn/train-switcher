import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/state/garage/garage_state.dart';
import '/ui/garage/widgets/garage_card.dart';

/// Every locomotive as a card, three in a row, in a list that scrolls (Nick 8.12.); it opens with the locomotive on
/// the stage in view. A tap puts a locomotive on the stage.
class GarageCards extends StatefulWidget {
  const GarageCards({super.key});

  static const int perRow = 3;
  static const double spacing = 10;
  static const double aspect = 1.25;

  @override
  State<GarageCards> createState() => _GarageCardsState();
}

class _GarageCardsState extends State<GarageCards> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    return LayoutBuilder(
      builder: (context, box) {
        final double cardH =
            (box.maxWidth - GarageCards.spacing * (GarageCards.perRow - 1)) / GarageCards.perRow / GarageCards.aspect;
        // the row of the locomotive on the stage in the middle of the view, once
        _scroll ??= ScrollController(
          initialScrollOffset: (s.index ~/ GarageCards.perRow * (cardH + GarageCards.spacing) - box.maxHeight / 3)
              .clamp(0, double.infinity),
        );
        return ShaderMask(
          // the cards fade out at the bottom edge, so it shows the list goes on
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, context.colors.text, context.colors.text, Colors.transparent],
            stops: [0, 16 / r.height, 1 - 24 / r.height, 1],
          ).createShader(r),
          blendMode: BlendMode.dstIn,
          child: GridView.count(
            controller: _scroll,
            crossAxisCount: GarageCards.perRow,
            childAspectRatio: GarageCards.aspect,
            mainAxisSpacing: GarageCards.spacing,
            crossAxisSpacing: GarageCards.spacing,
            padding: const EdgeInsets.only(top: 6, bottom: 24),
            children: [
              for (final (int i, Locomotive l) in Locomotive.values.indexed)
                GarageCard(
                  loco: l,
                  current: i == s.index,
                  selected: l == s.selected,
                  owned: s.owned.contains(l),
                  fresh: s.unseen.contains(l),
                  onTap: () => cubit.show(i),
                ),
            ],
          ),
        );
      },
    );
  }
}
