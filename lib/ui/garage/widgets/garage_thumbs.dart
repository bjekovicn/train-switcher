import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/state/garage/garage_state.dart';
import '/ui/garage/widgets/garage_thumb.dart';

/// Every locomotive in a row; the one on the stage scrolls into view.
class GarageThumbs extends StatefulWidget {
  const GarageThumbs({super.key});

  @override
  State<GarageThumbs> createState() => _GarageThumbsState();
}

class _GarageThumbsState extends State<GarageThumbs> {
  final ScrollController _scroll = ScrollController();
  static const double _step = 80;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(context.read<GarageCubit>().state.index, jump: true));
  }

  void _show(int i, {bool jump = false}) {
    if (!_scroll.hasClients) {
      return;
    }
    final double to = (i * _step - (_scroll.position.viewportDimension - _step) / 2).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (jump) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(to, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    return BlocListener<GarageCubit, GarageState>(
      listenWhen: (a, b) => a.index != b.index,
      listener: (context, st) => _show(st.index),
      child: SizedBox(
        height: 48,
        child: ListView.builder(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          itemCount: Locomotive.values.length,
          itemExtent: _step,
          itemBuilder: (context, i) {
            final Locomotive l = Locomotive.values[i];
            return GarageThumb(
              loco: l,
              current: i == s.index,
              selected: l == s.selected,
              owned: s.owned.contains(l),
              fresh: s.unseen.contains(l),
              onTap: () => cubit.show(i),
            );
          },
        ),
      ),
    );
  }
}
