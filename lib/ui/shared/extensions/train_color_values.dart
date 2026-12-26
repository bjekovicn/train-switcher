import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/entities/train_color.dart';
import '/core/theme/app_colors.dart';

extension TrainColorValues on AppColors {
  Color train(TrainColor c) => switch (c) {
    TrainColor.red => trainRed,
    TrainColor.blue => trainBlue,
    TrainColor.yellow => trainYellow,
    TrainColor.green => trainGreen,
    TrainColor.pink => trainPink,
    TrainColor.orange => trainOrange,
    TrainColor.white => trainWhite,
    TrainColor.black => trainBlack,
  };
}
