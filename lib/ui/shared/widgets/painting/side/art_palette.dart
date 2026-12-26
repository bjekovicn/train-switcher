import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/entities/train_color.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/loco_colors.dart';
import '/core/theme/scene_colors.dart';
import '/ui/shared/extensions/train_color_values.dart';

/// Every colour the side-view painters need, in one value.
@immutable
class ArtPalette {
  const ArtPalette({required this.app, required this.scene, required this.loco});

  factory ArtPalette.of(BuildContext context) =>
      ArtPalette(app: context.colors, scene: context.scenePalette, loco: context.locoColors);

  final AppColors app;
  final SceneColors scene;
  final LocoColors loco;

  Color get ink => scene.ink;
  Color get white => scene.white;

  Color car(TrainColor c) => app.train(c);

  /// The light a train colour gives: black glows blue-grey.
  Color glow(TrainColor c) => switch (c) {
    TrainColor.black => scene.darkGlow,
    TrainColor.white => scene.whiteGlow,
    _ => car(c),
  };

  /// The outline of a coloured thing: a light rim round black.
  Color line(TrainColor c) => c == TrainColor.black ? scene.darkRim : scene.ink;

  Color lighter(Color c, double k) => Color.lerp(c, scene.white, k)!;
  Color darker(Color c, double k) => Color.lerp(c, scene.ink, k)!;

  @override
  bool operator ==(Object other) =>
      other is ArtPalette && other.app == app && other.scene == scene && other.loco == loco;

  @override
  int get hashCode => Object.hash(app, scene, loco);
}
