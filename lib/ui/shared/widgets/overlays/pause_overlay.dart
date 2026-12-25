import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/game/game_stage.dart';
import '/ui/shared/widgets/overlays/level_list.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    required this.levels,
    required this.current,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
    this.side,
    super.key,
  });

  final List<String> levels;
  final int current;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  /// Shown on the left instead of the level list (the ride shows today's missions there).
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    // the game behind is blurred beyond reading, so a pause can never be used to look at the signs ahead
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: ColoredBox(
          color: context.colors.overlay,
          child: SafeArea(
            child: Center(
              child: FittedBox(
                child: SizedBox(
                  width: GameStage.width,
                  height: GameStage.height,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                    child: Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: side ?? LevelList(labels: levels, current: current),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
