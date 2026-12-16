import 'package:material_ui/material_ui.dart';

import '/ui/shared/widgets/game_stage.dart';

/// The in-game controls (score, lives, pause, speedometer, stash) drawn [scale] times bigger than the scene under
/// them: on a phone the stage is often scaled below 1 and testers found them small. The children are laid out on
/// a stage [scale] times smaller and blown up to cover the real one, so they keep their places at the edges, and a
/// tap that misses them still reaches the scene. Goes straight into the stage's Stack.
class HudLayer extends StatelessWidget {
  const HudLayer({required this.children, super.key});

  static const double scale = 1.2;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: FittedBox(
        child: SizedBox(
          width: GameStage.width / scale,
          height: GameStage.height / scale,
          child: Stack(children: children),
        ),
      ),
    );
  }
}
