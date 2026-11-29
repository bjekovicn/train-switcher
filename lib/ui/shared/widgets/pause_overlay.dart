import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/big_button.dart';
import '/ui/shared/widgets/level_list.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    required this.levels,
    required this.current,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
    super.key,
  });

  final List<String> levels;
  final int current;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.overlay,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: LevelList(labels: levels, current: current),
              ),
            ),
            const SizedBox(width: 28),
            SizedBox(
              width: 300,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BigButton(label: context.l10n.resume, primary: true, onPressed: onResume),
                  const SizedBox(height: 12),
                  BigButton(label: context.l10n.restart, onPressed: onRestart),
                  const SizedBox(height: 12),
                  BigButton(label: context.l10n.mainMenu, onPressed: onMenu),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
