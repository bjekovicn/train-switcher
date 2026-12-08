import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/state/garage/garage_state.dart';
import '/ui/garage/widgets/yard_painter.dart';
import '/ui/garage/widgets/yard_sign.dart';
import '/ui/garage/widgets/yard_spot.dart';

/// Every locomotive parked in a depot yard (Nick 8.12.: instead of a grid of cards): four numbered sidings of five, coming
/// in from the left and ending at buffer stops. A tap puts a locomotive on the stage; it then stands in a spotlight and
/// its siding lights up.
class GarageYard extends StatelessWidget {
  const GarageYard({super.key});

  static const int perRow = 5;

  /// Room on the left where the sidings fade in.
  static const double lead = 34;

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    const List<Locomotive> all = Locomotive.values;
    final int rows = (all.length / perRow).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        const double margin = 16;
        final double rowH = ((box.maxHeight - 2 * margin) / rows).clamp(0, 74);
        final double scale = (rowH / 70).clamp(0.75, 1.05);
        final double bumper = 8 * scale;
        final double slotW = (box.maxWidth - lead - bumper - 14) / perRow;
        final double h = rowH * rows + 2 * margin;
        return Center(
          child: Container(
            width: box.maxWidth,
            height: h,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.colors.panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.colors.line, width: 1.5),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: YardPainter(
                      colors: context.colors,
                      rows: rows,
                      scale: scale,
                      lit: s.index ~/ perRow,
                      end: 6,
                      margin: margin,
                    ),
                  ),
                ),
                for (int r = 0; r < rows; r++)
                  Positioned(
                    left: 4,
                    top: margin + rowH * r,
                    width: lead - 8,
                    height: rowH,
                    child: Center(child: YardSign(number: r + 1)),
                  ),
                for (final (int i, Locomotive l) in all.indexed)
                  Positioned(
                    left: lead + slotW * (i % perRow),
                    top: margin + rowH * (i ~/ perRow),
                    width: slotW,
                    height: rowH,
                    child: YardSpot(
                      loco: l,
                      scale: scale,
                      current: i == s.index,
                      selected: l == s.selected,
                      owned: s.owned.contains(l),
                      fresh: s.unseen.contains(l),
                      onTap: () => cubit.show(i),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
