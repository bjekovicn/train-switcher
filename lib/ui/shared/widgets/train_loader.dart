import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/loco_view.dart';

/// The loading indicator: a little train on a running track, a different garage locomotive every couple of
/// seconds (Nick 6.12.: our trains instead of the standard spinner).
class TrainLoader extends StatefulWidget {
  const TrainLoader({super.key});

  @override
  State<TrainLoader> createState() => _TrainLoaderState();
}

class _TrainLoaderState extends State<TrainLoader> {
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      setState(() => _i = (_i + 1) % Locomotive.values.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: ClipRRect(
          key: ValueKey(_i),
          borderRadius: BorderRadius.circular(10),
          child: LocoView(loco: Locomotive.values[_i], width: 190, height: 40, scale: 1, cars: 2, run: true, lights: 1),
        ),
      ),
    );
  }
}
