import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/state/garage/garage_state.dart';
import '/ui/garage/widgets/garage_thumb.dart';

/// Every locomotive, four in a row; a tap puts it on the stage.
class GarageThumbs extends StatelessWidget {
  const GarageThumbs({super.key});

  static const int perRow = 4;

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    return GridView.count(
      crossAxisCount: perRow,
      childAspectRatio: 80 / 48,
      mainAxisSpacing: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final (int i, Locomotive l) in Locomotive.values.indexed)
          GarageThumb(
            loco: l,
            current: i == s.index,
            selected: l == s.selected,
            owned: s.owned.contains(l),
            fresh: s.unseen.contains(l),
            onTap: () => cubit.show(i),
          ),
      ],
    );
  }
}
